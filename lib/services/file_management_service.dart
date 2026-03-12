import 'dart:io';
import 'package:path/path.dart' as p;
import '../core/utils/file_utils.dart';

class FileManagementService {
  Future<String> saveScannedImage(
    String sourcePath,
    String documentId,
    int pageIndex,
  ) async {
    final docDir = await FileUtils.getDocumentDir(documentId);
    final ext = p.extension(sourcePath);
    final fileName = 'page_$pageIndex$ext';
    return FileUtils.copyFile(sourcePath, docDir, fileName);
  }

  Future<String> saveSignature(String sourcePath, String signatureId) async {
    final sigDir = await FileUtils.getSignatureDir();
    final fileName = '$signatureId.png';
    return FileUtils.copyFile(sourcePath, sigDir, fileName);
  }

  Future<void> deleteDocument(String documentId) async {
    await FileUtils.deleteDocumentDir(documentId);
  }

  Future<void> deleteSignatureFile(String path) async {
    await FileUtils.deleteFile(path);
  }

  Future<String> saveThumbnail(String sourcePath, String documentId) async {
    final docDir = await FileUtils.getDocumentDir(documentId);
    final thumbnailPath = p.join(docDir, 'thumbnail.jpg');
    final file = File(sourcePath);
    await file.copy(thumbnailPath);
    return thumbnailPath;
  }
}
