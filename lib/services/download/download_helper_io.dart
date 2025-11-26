// lib/services/download/download_helper_io.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

Future<void> downloadFile(
  Uint8List bytes,
  String fileName, {
  String? mimeType,
}) async {
  try {
    // Obtenir le répertoire de téléchargement
    Directory? directory;

    if (Platform.isAndroid) {
      // Sur Android, utiliser le dossier Downloads ou le cache externe
      directory = await getExternalStorageDirectory();
      if (directory != null) {
        // Créer un sous-dossier "exports" pour organiser les fichiers
        final exportDir = Directory('${directory.path}/exports');
        if (!await exportDir.exists()) {
          await exportDir.create(recursive: true);
        }
        directory = exportDir;
      }
    } else if (Platform.isIOS) {
      // Sur iOS, utiliser le dossier documents de l'app
      directory = await getApplicationDocumentsDirectory();
    }

    directory ??= await getTemporaryDirectory();

    // Créer le fichier
    final filePath = '${directory.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(bytes);

    debugPrint('✅ Fichier sauvegardé : $filePath');

    // Ouvrir le fichier automatiquement
    final result = await OpenFilex.open(filePath);

    if (result.type != ResultType.done) {
      debugPrint('⚠️ Impossible d\'ouvrir le fichier: ${result.message}');
    }
  } catch (e) {
    debugPrint('❌ Erreur téléchargement Mobile: $e');
    rethrow;
  }
}
