import 'package:suuqsade/config/constants.dart';

/// SHEIN/Amazon shares often paste marketing text plus a URL on its own line.
String normalizeProductLinkInput(String raw) {
  final trimmed = raw.trim();
  return extractProductUrl(trimmed) ?? trimmed;
}

String? extractProductUrl(String text) {
  final match = RegExp(
    r'https?://[^\s<>"\]]+',
    caseSensitive: false,
  ).firstMatch(text);
  if (match == null) {
    return null;
  }

  return match.group(0)!.replaceAll(RegExp(r'[)\],.!?]+$'), '');
}

bool isSupportedProductLink(String link) {
  return RegExp(supportedLinkPattern, caseSensitive: false).hasMatch(link);
}
