// lib/services/download/download_helper_stub.dart
import 'dart:typed_data';

Future<void> downloadFile(
  Uint8List bytes,
  String fileName, {
  String? mimeType,
}) {
  throw UnsupportedError('Plateforme non supportée');
}