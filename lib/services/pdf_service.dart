import '../core/utils/pdf_utils.dart';

class PdfService {
  Future<String> generatePdf(List<String> imagePaths, String documentId) async {
    return PdfUtils.generatePdf(imagePaths, documentId);
  }

  Future<String> generatePdfWithSignatures(
    List<Map<String, dynamic>> pageData,
    String documentId,
  ) async {
    return PdfUtils.generatePdfWithSignatures(pageData, documentId);
  }
}
