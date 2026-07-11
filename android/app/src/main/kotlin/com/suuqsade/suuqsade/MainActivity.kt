package com.suuqsade.suuqsade

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Bundle
import android.telecom.PhoneAccountHandle
import android.telecom.TelecomManager
import android.telephony.SubscriptionManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val ussdChannelName = "com.suuqsade.suuqsade/ussd"
    private val linksChannelName = "com.suuqsade.suuqsade/links"
    private val sheinPackageName = "com.zzkko"
    private val callPermissionsRequestCode = 1001
    private val readPhoneStateRequestCode = 1002

    private var pendingCall: PendingCall? = null
    private var pendingSimCardsResult: MethodChannel.Result? = null

    private data class PendingCall(
        val ussd: String,
        val slotIndex: Int,
        val subscriptionId: Int,
        val result: MethodChannel.Result,
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ussdChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSimCards" -> provideSimCards(result)
                    "callUssd" -> {
                        val ussd = call.argument<String>("ussd")
                        val slotIndex = call.argument<Int>("slotIndex") ?: 0
                        val subscriptionId = call.argument<Int>("subscriptionId") ?: -1
                        if (ussd.isNullOrBlank()) {
                            result.success(false)
                        } else {
                            placeUssdCall(ussd, slotIndex, subscriptionId, result)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, linksChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openShein" -> {
                        val url = call.argument<String>("url")
                        if (url.isNullOrBlank()) {
                            result.success(false)
                        } else {
                            result.success(openSheinLink(url))
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun openSheinLink(url: String): Boolean {
        val webUri = Uri.parse(url)
        val path = webUri.path?.takeIf { it.isNotEmpty() } ?: "/"
        val querySuffix = webUri.query?.let { "?$it" } ?: ""
        val candidates = listOf(
            Uri.parse("sheinlink://open?url=${Uri.encode(url)}"),
            Uri.parse("sheinlink://applink$path$querySuffix"),
            webUri,
        )

        for (uri in candidates) {
            if (launchViewIntent(uri, sheinPackageName)) {
                return true
            }
        }

        for (uri in candidates) {
            if (launchViewIntent(uri, packageName = null)) {
                return true
            }
        }

        return false
    }

    private fun launchViewIntent(uri: Uri, packageName: String?): Boolean {
        val intent = Intent(Intent.ACTION_VIEW, uri).apply {
            addCategory(Intent.CATEGORY_BROWSABLE)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (!packageName.isNullOrBlank()) {
                setPackage(packageName)
            }
        }

        return if (intent.resolveActivity(packageManager) != null) {
            startActivity(intent)
            true
        } else {
            false
        }
    }

    private fun provideSimCards(result: MethodChannel.Result) {
        if (!hasReadPhoneStatePermission()) {
            pendingSimCardsResult = result
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.READ_PHONE_STATE),
                readPhoneStateRequestCode,
            )
            return
        }
        result.success(listSimCards())
    }

    @SuppressLint("MissingPermission")
    private fun listSimCards(): List<Map<String, Any>> {
        if (!hasReadPhoneStatePermission()) {
            return emptyList()
        }

        return try {
            val subscriptionManager =
                getSystemService(Context.TELEPHONY_SUBSCRIPTION_SERVICE) as SubscriptionManager
            val subscriptions = subscriptionManager.activeSubscriptionInfoList ?: return emptyList()

            subscriptions
                .sortedBy { it.simSlotIndex }
                .map { info ->
                    val slot = info.simSlotIndex
                    val label = info.displayName?.toString()?.trim().orEmpty()
                    val carrier = info.carrierName?.toString()?.trim().orEmpty()
                    mapOf(
                        "subscriptionId" to info.subscriptionId,
                        "slotIndex" to slot,
                        "displayName" to if (label.isNotEmpty()) label else "SIM ${slot + 1}",
                        "carrierName" to carrier,
                    )
                }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun placeUssdCall(
        ussd: String,
        slotIndex: Int,
        subscriptionId: Int,
        result: MethodChannel.Result,
    ) {
        if (!hasCallPhonePermission()) {
            pendingCall = PendingCall(ussd, slotIndex, subscriptionId, result)
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.CALL_PHONE),
                callPermissionsRequestCode,
            )
            return
        }
        launchCall(ussd, slotIndex, subscriptionId, result)
    }

    private fun launchCall(
        ussd: String,
        slotIndex: Int,
        subscriptionId: Int,
        result: MethodChannel.Result,
    ) {
        val uri = buildTelUri(ussd)
        val handle = resolvePhoneAccountHandle(slotIndex, subscriptionId)

        when {
            tryPlaceCall(uri, handle, slotIndex, subscriptionId) -> result.success(true)
            tryActionCall(uri, handle, slotIndex, subscriptionId) -> result.success(true)
            tryActionDial(uri, slotIndex, subscriptionId) -> result.success(true)
            else -> result.success(false)
        }
    }

    private fun buildTelUri(ussd: String): Uri = Uri.fromParts("tel", ussd, null)

    private fun resolvePhoneAccountHandle(
        slotIndex: Int,
        subscriptionId: Int,
    ): PhoneAccountHandle? {
        if (!hasCallPhonePermission()) {
            return null
        }

        return try {
            val telecomManager = getSystemService(Context.TELECOM_SERVICE) as TelecomManager
            findPhoneAccountHandle(telecomManager, subscriptionId, slotIndex)
        } catch (_: Exception) {
            null
        }
    }

    @SuppressLint("MissingPermission")
    private fun tryPlaceCall(
        uri: Uri,
        handle: PhoneAccountHandle?,
        slotIndex: Int,
        subscriptionId: Int,
    ): Boolean {
        if (!hasCallPhonePermission()) {
            return false
        }

        return try {
            val telecomManager = getSystemService(Context.TELECOM_SERVICE) as TelecomManager
            val extras = Bundle()
            handle?.let { extras.putParcelable(TelecomManager.EXTRA_PHONE_ACCOUNT_HANDLE, it) }
            applyDualSimExtras(extras, slotIndex, subscriptionId)
            telecomManager.placeCall(uri, extras)
            true
        } catch (_: Exception) {
            false
        }
    }

    @SuppressLint("MissingPermission")
    private fun tryActionCall(
        uri: Uri,
        handle: PhoneAccountHandle?,
        slotIndex: Int,
        subscriptionId: Int,
    ): Boolean {
        if (!hasCallPhonePermission()) {
            return false
        }

        return try {
            val intent = Intent(Intent.ACTION_CALL, uri)
            handle?.let { intent.putExtra(TelecomManager.EXTRA_PHONE_ACCOUNT_HANDLE, it) }
            applyDualSimExtras(intent, slotIndex, subscriptionId)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun tryActionDial(
        uri: Uri,
        slotIndex: Int,
        subscriptionId: Int,
    ): Boolean {
        return try {
            val intent = Intent(Intent.ACTION_DIAL, uri)
            applyDualSimExtras(intent, slotIndex, subscriptionId)
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun applyDualSimExtras(target: Intent, slotIndex: Int, subscriptionId: Int) {
        target.putExtra("com.android.phone.force.slot", true)
        target.putExtra("com.android.phone.extra.slot", slotIndex)
        target.putExtra("slot", slotIndex)
        target.putExtra("simSlot", slotIndex)
        target.putExtra("slot_id", slotIndex)
        target.putExtra("simId", slotIndex)
        target.putExtra("simnum", slotIndex)
        target.putExtra("phone", slotIndex)
        target.putExtra("android.telecom.extra.SLOT_ID", slotIndex)
        if (subscriptionId >= 0) {
            target.putExtra("subscription", subscriptionId)
            target.putExtra("Subscription", subscriptionId)
            target.putExtra("android.telecom.extra.SUBSCRIPTION_ID", subscriptionId)
        }
    }

    private fun applyDualSimExtras(target: Bundle, slotIndex: Int, subscriptionId: Int) {
        target.putBoolean("com.android.phone.force.slot", true)
        target.putInt("com.android.phone.extra.slot", slotIndex)
        target.putInt("slot", slotIndex)
        target.putInt("simSlot", slotIndex)
        target.putInt("slot_id", slotIndex)
        target.putInt("simId", slotIndex)
        target.putInt("simnum", slotIndex)
        target.putInt("phone", slotIndex)
        target.putInt("android.telecom.extra.SLOT_ID", slotIndex)
        if (subscriptionId >= 0) {
            target.putInt("subscription", subscriptionId)
            target.putInt("Subscription", subscriptionId)
            target.putInt("android.telecom.extra.SUBSCRIPTION_ID", subscriptionId)
        }
    }

    @SuppressLint("MissingPermission")
    private fun findPhoneAccountHandle(
        telecomManager: TelecomManager,
        subscriptionId: Int,
        slotIndex: Int,
    ): PhoneAccountHandle? {
        val accounts = telecomManager.callCapablePhoneAccounts
        if (accounts.isEmpty()) {
            return null
        }

        if (subscriptionId >= 0) {
            for (handle in accounts) {
                val account = telecomManager.getPhoneAccount(handle) ?: continue
                val id = account.accountHandle.id
                if (id.contains(subscriptionId.toString())) {
                    return handle
                }
            }
        }

        if (slotIndex in accounts.indices) {
            return accounts[slotIndex]
        }

        return accounts.firstOrNull()
    }

    private fun hasCallPhonePermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE) ==
            PackageManager.PERMISSION_GRANTED

    private fun hasReadPhoneStatePermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.READ_PHONE_STATE) ==
            PackageManager.PERMISSION_GRANTED

    @Deprecated("Deprecated in Java")
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        when (requestCode) {
            callPermissionsRequestCode -> {
                val pending = pendingCall
                pendingCall = null
                if (pending != null) {
                    if (grantResults.isNotEmpty() &&
                        grantResults[0] == PackageManager.PERMISSION_GRANTED
                    ) {
                        launchCall(
                            pending.ussd,
                            pending.slotIndex,
                            pending.subscriptionId,
                            pending.result,
                        )
                    } else {
                        // Permission denied: still try opening the dialer without auto-call.
                        val uri = buildTelUri(pending.ussd)
                        if (tryActionDial(uri, pending.slotIndex, pending.subscriptionId)) {
                            pending.result.success(true)
                        } else {
                            pending.result.success(false)
                        }
                    }
                }
            }
            readPhoneStateRequestCode -> {
                val pending = pendingSimCardsResult
                pendingSimCardsResult = null
                if (grantResults.isNotEmpty() &&
                    grantResults[0] == PackageManager.PERMISSION_GRANTED
                ) {
                    pending?.success(listSimCards())
                } else {
                    pending?.success(emptyList<Map<String, Any>>())
                }
            }
            else -> super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        }
    }
}
