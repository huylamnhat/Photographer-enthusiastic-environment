import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class PickedLocalImage {
  final String name;
  final String dataUrl;
  final int sizeBytes;

  PickedLocalImage({
    required this.name,
    required this.dataUrl,
    required this.sizeBytes,
  });
}

Future<List<PickedLocalImage>> pickLocalImagesFromComputer({
  bool multiple = true,
  bool preserveOriginal = false,
}) async {
  return [];
}

String sanitizeGoogleDriveUrl(String raw) {
  final trimmed = raw.trim();
  final folderIdMatch = RegExp(r'/folders/([a-zA-Z0-9_-]{15,})').firstMatch(trimmed);
  if (folderIdMatch != null && folderIdMatch.group(1) != null) {
    return 'https://drive.google.com/drive/folders/${folderIdMatch.group(1)}?usp=sharing';
  }
  final match = RegExp(r'https?://[^\s\]\)\"''<>]+').firstMatch(trimmed);
  if (match != null) {
    return match.group(0)!.replaceAll(RegExp(r'[.,;:\]\)]+$'), '');
  }
  final cleaned = trimmed.replaceAll(RegExp(r'[\]\)\s]+$'), '');
  if (cleaned.startsWith('drive.google.com/')) {
    return 'https://$cleaned';
  }
  return cleaned;
}

Future<String> copyTextSafe(String rawText) async {
  final clean = sanitizeGoogleDriveUrl(rawText);
  try {
    await Clipboard.setData(ClipboardData(text: clean));
  } catch (_) {}
  return clean;
}

Future<bool> openUrlInNewTab(String rawUrl) async {
  final clean = sanitizeGoogleDriveUrl(rawUrl);
  if (clean.isEmpty) return false;
  final uri = Uri.tryParse(clean);
  if (uri == null) return false;

  try {
    final launchedExternal = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (launchedExternal) return true;
  } catch (_) {}

  try {
    return await launchUrl(uri, mode: LaunchMode.platformDefault);
  } catch (_) {
    return false;
  }
}
