// lib/services/download/download_helper_web.dart
import 'dart:js_interop';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

Future<void> downloadFile(
  Uint8List bytes,
  String fileName, {
  String? mimeType,
}) async {
  try {
    final options = web.BlobPropertyBag();
    if (mimeType != null) {
      options.type = mimeType;
    }

    final blob = web.Blob([bytes.toJS].toJS, options);
    final url = web.URL.createObjectURL(blob);

    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = url;
    anchor.download = fileName;
    anchor.style.display = 'none';

    web.document.body?.appendChild(anchor);
    anchor.click();

    Future.delayed(const Duration(milliseconds: 100), () {
      anchor.remove();
      web.URL.revokeObjectURL(url);
    });

    debugPrint('✅ Téléchargement Web réussi : $fileName');
  } catch (e) {
    debugPrint('❌ Erreur téléchargement Web: $e');
    rethrow;
  }
}
