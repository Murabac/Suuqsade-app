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
  final host = Uri.tryParse(link)?.host.toLowerCase();
  if (host == null || host.isEmpty) {
    return false;
  }

  if (host == 'shein.com' || host.endsWith('.shein.com')) {
    return true;
  }

  return RegExp(r'(^|\.)amazon\.[a-z]{2,}$').hasMatch(host);
}
