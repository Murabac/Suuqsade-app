import 'dart:io';

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const sheinStoreUrl = 'https://www.shein.com/';
const amazonStoreUrl = 'https://www.amazon.ae/';
const _linksChannel = MethodChannel('com.suuqsade.suuqsade/links');

bool isSheinLink(String url) {
  final host = Uri.tryParse(url)?.host.toLowerCase();
  if (host == null) {
    return false;
  }

  return host == 'shein.com' || host.endsWith('.shein.com');
}

bool isAmazonLink(String url) {
  final host = Uri.tryParse(url)?.host.toLowerCase();
  if (host == null) {
    return false;
  }

  return RegExp(r'(^|\.)amazon\.[a-z]{2,}$').hasMatch(host);
}

/// Opens the retailer app when installed, otherwise the product page in the browser.
Future<bool> openProductLink(String productLink) async {
  if (isSheinLink(productLink)) {
    if (await _openSheinNative(productLink)) {
      return true;
    }

    for (final candidate in _sheinLaunchCandidates(Uri.parse(productLink))) {
      if (await _tryLaunch(candidate)) {
        return true;
      }
    }
  }

  return _tryLaunch(Uri.parse(productLink));
}

/// Opens the Shein app when installed, otherwise [sheinStoreUrl].
Future<bool> openSheinStore() => openProductLink(sheinStoreUrl);

/// Opens the Amazon UAE storefront in the browser.
Future<bool> openAmazonStore() => _tryLaunch(Uri.parse(amazonStoreUrl));

Future<bool> _openSheinNative(String url) async {
  if (!Platform.isAndroid) {
    return false;
  }

  try {
    final opened = await _linksChannel.invokeMethod<bool>(
      'openShein',
      {'url': url},
    );
    return opened ?? false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}

Future<bool> _tryLaunch(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

List<Uri> _sheinLaunchCandidates(Uri webUri) {
  final webUrl = webUri.toString();
  final path = webUri.path.isNotEmpty ? webUri.path : '/';
  final query = webUri.hasQuery ? '?${webUri.query}' : '';

  return [
    Uri.parse('sheinlink://open?url=${Uri.encodeComponent(webUrl)}'),
    Uri.parse('sheinlink://applink$path$query'),
    webUri,
  ];
}
