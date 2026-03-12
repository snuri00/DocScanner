import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../constants/app_assets.dart';

class FileUtils {
  static Future<String> get appDir async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  static Future<String> getDocumentDir(String documentId) async {
    final base = await appDir;
    final dir = Directory(p.join(base, AppAssets.documentsDir, documentId));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir.path;
  }

  static Future<String> getSignatureDir() async {
    final base = await appDir;
    final dir = Directory(p.join(base, AppAssets.signaturesDir));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir.path;
  }

  static Future<void> deleteDocumentDir(String documentId) async {
    final base = await appDir;
    final dir = Directory(p.join(base, AppAssets.documentsDir, documentId));
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  static Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static Future<String> copyFile(String sourcePath, String destDir, String fileName) async {
    final file = File(sourcePath);
    final destPath = p.join(destDir, fileName);
    await file.copy(destPath);
    return destPath;
  }
}
