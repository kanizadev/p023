import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:p023/core/constants/app_constants.dart';

class ImageUtils {
  ImageUtils._();

  static Future<Uint8List> compressBytes(Uint8List bytes) async {
    return Uint8List.fromList(
      await FlutterImageCompress.compressWithList(
        bytes,
        quality: AppConstants.imageQuality,
        minWidth: AppConstants.imageMaxWidth,
        minHeight: AppConstants.imageMaxWidth,
      ),
    );
  }
}
