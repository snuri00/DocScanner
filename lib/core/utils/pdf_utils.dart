import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../utils/file_utils.dart';
import 'package:path/path.dart' as p;

class PdfUtils {
  static Future<String> generatePdf(
    List<String> imagePaths,
    String documentId,
  ) async {
    final pdf = pw.Document();

    for (final imagePath in imagePaths) {
      final imageBytes = await File(imagePath).readAsBytes();
      final decoded = img.decodeImage(imageBytes)!;
      final image = pw.MemoryImage(imageBytes);

      final pageFormat = PdfPageFormat(
        decoded.width.toDouble(),
        decoded.height.toDouble(),
      );

      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: pw.EdgeInsets.zero,
          build: (context) => pw.Image(image, fit: pw.BoxFit.fill),
        ),
      );
    }

    final docDir = await FileUtils.getDocumentDir(documentId);
    final outputPath = p.join(docDir, 'document.pdf');
    final file = File(outputPath);
    await file.writeAsBytes(await pdf.save());
    return outputPath;
  }

  static Future<String> generatePdfWithSignatures(
    List<Map<String, dynamic>> pageData,
    String documentId,
  ) async {
    final pdf = pw.Document();

    for (final data in pageData) {
      final imagePath = data['imagePath'] as String;
      final signaturePath = data['signaturePath'] as String?;
      final sigX = data['signatureX'] as double?;
      final sigY = data['signatureY'] as double?;
      final sigW = data['signatureWidth'] as double?;
      final sigH = data['signatureHeight'] as double?;

      final imageBytes = await File(imagePath).readAsBytes();
      final decoded = img.decodeImage(imageBytes)!;
      final image = pw.MemoryImage(imageBytes);

      final pageW = decoded.width.toDouble();
      final pageH = decoded.height.toDouble();
      final pageFormat = PdfPageFormat(pageW, pageH);

      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: pw.EdgeInsets.zero,
          build: (context) {
            final children = <pw.Widget>[
              pw.Positioned.fill(
                child: pw.Image(image, fit: pw.BoxFit.fill),
              ),
            ];

            if (signaturePath != null && sigX != null && sigY != null) {
              final sigFile = File(signaturePath);
              if (sigFile.existsSync()) {
                final sigBytes = sigFile.readAsBytesSync();
                final sigImage = pw.MemoryImage(sigBytes);
                children.add(
                  pw.Positioned(
                    left: sigX * pageW,
                    top: sigY * pageH,
                    child: pw.Image(
                      sigImage,
                      width: (sigW ?? 0.2) * pageW,
                      height: (sigH ?? 0.1) * pageH,
                    ),
                  ),
                );
              }
            }

            return pw.Stack(children: children);
          },
        ),
      );
    }

    final docDir = await FileUtils.getDocumentDir(documentId);
    final outputPath = p.join(docDir, 'document.pdf');
    final file = File(outputPath);
    await file.writeAsBytes(await pdf.save());
    return outputPath;
  }
}
