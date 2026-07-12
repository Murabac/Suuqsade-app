import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:url_launcher/url_launcher.dart';

const _ussdChannel = MethodChannel('com.suuqsade.suuqsade/ussd');

bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

enum DialUssdResult { success, cancelled, failed }

class SimCard {
  const SimCard({
    required this.subscriptionId,
    required this.slotIndex,
    required this.displayName,
    required this.carrierName,
  });

  final int subscriptionId;
  final int slotIndex;
  final String displayName;
  final String carrierName;

  factory SimCard.fromMap(Map<dynamic, dynamic> map) {
    return SimCard(
      subscriptionId: map['subscriptionId'] as int? ?? -1,
      slotIndex: map['slotIndex'] as int? ?? 0,
      displayName: map['displayName'] as String? ?? 'SIM',
      carrierName: map['carrierName'] as String? ?? '',
    );
  }

  String subtitle(String Function(int slot) simSlotLabel) =>
      carrierName.isNotEmpty ? carrierName : simSlotLabel(slotIndex + 1);
}

String ussdPrefixForMethod(String method) {
  switch (method) {
    case 'edahab':
      return '113';
    case 'zaad':
    default:
      return '883';
  }
}

String buildUssdCode({
  required String method,
  required String merchantNumber,
  required String amountDigits,
}) {
  final dialAmount = amountDigits.replaceAll('.', '*');
  final prefix = ussdPrefixForMethod(method);
  return '*$prefix*$merchantNumber*$dialAmount#';
}

Future<List<SimCard>> getSimCards() async {
  if (!_isAndroid) {
    return const [];
  }

  try {
    final result = await _ussdChannel.invokeMethod<List<dynamic>>('getSimCards');
    return result
            ?.map((entry) => SimCard.fromMap(Map<dynamic, dynamic>.from(entry as Map)))
            .toList() ??
        const [];
  } on PlatformException {
    return const [];
  }
}

Future<bool> dialUssd(
  String ussd, {
  SimCard? sim,
}) async {
  if (_isAndroid) {
    try {
      final result = await _ussdChannel.invokeMethod<bool>(
        'callUssd',
        {
          'ussd': ussd,
          'slotIndex': sim?.slotIndex ?? 0,
          'subscriptionId': sim?.subscriptionId ?? -1,
        },
      );
      if (result == true) {
        return true;
      }
    } on PlatformException {
      // Fall through to url_launcher below.
    }
  }

  return _launchDialerFallback(ussd);
}

Future<bool> _launchDialerFallback(String ussd) async {
  final dialUri = Uri.parse('tel:${ussd.replaceAll('#', '%23')}');
  try {
    if (!await canLaunchUrl(dialUri)) {
      return false;
    }
    return await launchUrl(dialUri);
  } catch (_) {
    return false;
  }
}

Future<DialUssdResult> dialUssdWithSimPicker({
  required BuildContext context,
  required String ussd,
  required String chooseSimTitle,
  required String Function(int slot) simSlotLabel,
}) async {
  if (!_isAndroid) {
    final ok = await dialUssd(ussd);
    return ok ? DialUssdResult.success : DialUssdResult.failed;
  }

  final sims = await getSimCards();
  if (!context.mounted) {
    return DialUssdResult.cancelled;
  }

  final cards = sims.isNotEmpty
      ? sims
      : [
          SimCard(
            subscriptionId: -1,
            slotIndex: 0,
            displayName: simSlotLabel(1),
            carrierName: '',
          ),
          SimCard(
            subscriptionId: -1,
            slotIndex: 1,
            displayName: simSlotLabel(2),
            carrierName: '',
          ),
        ];

  final SimCard? selected;
  if (cards.length <= 1) {
    selected = cards.first;
  } else {
    selected = await showModalBottomSheet<SimCard>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  chooseSimTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ...cards.map(
                  (sim) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primarySoft,
                      child: Text(
                        '${sim.slotIndex + 1}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(
                      sim.displayName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(sim.subtitle(simSlotLabel)),
                    onTap: () => Navigator.pop(sheetContext, sim),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null) {
      return DialUssdResult.cancelled;
    }
  }

  final ok = await dialUssd(ussd, sim: selected);
  return ok ? DialUssdResult.success : DialUssdResult.failed;
}
