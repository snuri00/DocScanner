import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;

enum FilterType { original, blackAndWhite, grayscale, enhanced }

class ImageUtils {
  static Future<String> applyFilter(
    String imagePath,
    FilterType filterType,
    String outputDir,
  ) async {
    if (filterType == FilterType.original) return imagePath;

    final bytes = await File(imagePath).readAsBytes();
    final processed = await compute(_processImage, _FilterParams(bytes, filterType));

    final outputPath = p.join(
      outputDir,
      'filtered_${filterType.name}_${p.basename(imagePath)}',
    );
    await File(outputPath).writeAsBytes(processed);
    return outputPath;
  }

  static Uint8List _processImage(_FilterParams params) {
    final image = img.decodeImage(params.bytes);
    if (image == null) return params.bytes;

    img.Image processed;
    switch (params.filterType) {
      case FilterType.blackAndWhite:
        processed = img.grayscale(image);
        processed = img.adjustColor(processed, contrast: 1.5);
        for (final pixel in processed) {
          final avg = pixel.r.toInt();
          final val = avg > 128 ? 255 : 0;
          pixel.r = val.toDouble();
          pixel.g = val.toDouble();
          pixel.b = val.toDouble();
        }
      case FilterType.grayscale:
        processed = img.grayscale(image);
      case FilterType.enhanced:
        processed = img.adjustColor(image, contrast: 1.3, brightness: 1.05);
        processed = img.gaussianBlur(processed, radius: 1);
      case FilterType.original:
        processed = image;
    }

    return Uint8List.fromList(img.encodeJpg(processed, quality: 90));
  }

  static Future<String> compressImage(String imagePath, String outputPath) async {
    final result = await FlutterImageCompress.compressAndGetFile(
      imagePath,
      outputPath,
      quality: 85,
      minWidth: 1920,
      minHeight: 1080,
    );
    return result?.path ?? imagePath;
  }

  static Future<String> createThumbnail(String imagePath, String outputPath) async {
    final result = await FlutterImageCompress.compressAndGetFile(
      imagePath,
      outputPath,
      quality: 70,
      minWidth: 300,
      minHeight: 400,
    );
    return result?.path ?? imagePath;
  }
}

class _FilterParams {
  final Uint8List bytes;
  final FilterType filterType;
  _FilterParams(this.bytes, this.filterType);
}
