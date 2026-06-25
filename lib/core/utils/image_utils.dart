import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:p023/core/constants/app_constants.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageUtils {
  ImageUtils._();

  static Future<File> compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = p.join(
      dir.path,
      'compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: AppConstants.imageQuality,
      minWidth: AppConstants.imageMaxWidth,
      minHeight: AppConstants.imageMaxWidth,
    );

    if (result == null) return file;
    return File(result.path);
  }

  static Future<Uint8List> fileToBytes(File file) => file.readAsBytes();
}
