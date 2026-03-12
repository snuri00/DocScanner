import 'package:share_plus/share_plus.dart';

class ShareService {
  Future<void> sharePdf(String pdfPath) async {
    await Share.shareXFiles([XFile(pdfPath)]);
  }

  Future<void> shareImage(String imagePath) async {
    await Share.shareXFiles([XFile(imagePath)]);
  }
}
