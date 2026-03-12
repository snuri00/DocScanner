import 'package:cunning_document_scanner/cunning_document_scanner.dart';

class CameraService {
  Future<List<String>> scanDocument() async {
    final images = await CunningDocumentScanner.getPictures(
      noOfPages: 10,
      isGalleryImportAllowed: true,
    );
    return images ?? [];
  }
}
