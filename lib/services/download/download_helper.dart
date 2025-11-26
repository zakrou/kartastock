// lib/services/download/download_helper.dart
import 'dart:typed_data';

// Import conditionnel
export 'download_helper_stub.dart'
    if (dart.library.html) 'download_helper_web.dart'
    if (dart.library.io) 'download_helper_io.dart';

abstract class DownloadHelper {
  static Future<void> downloadFile(
    Uint8List bytes,
    String fileName, {
    String? mimeType,
  }) {
    throw UnimplementedError();
  }
}