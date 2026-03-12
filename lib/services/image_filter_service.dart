import '../core/utils/image_utils.dart';

class ImageFilterService {
  Future<String> applyFilter(
    String imagePath,
    FilterType filterType,
    String outputDir,
  ) async {
    return ImageUtils.applyFilter(imagePath, filterType, outputDir);
  }

  Future<String> compressImage(String imagePath, String outputPath) async {
    return ImageUtils.compressImage(imagePath, outputPath);
  }

  Future<String> createThumbnail(String imagePath, String outputPath) async {
    return ImageUtils.createThumbnail(imagePath, outputPath);
  }
}
