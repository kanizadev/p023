import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:p023/core/constants/app_constants.dart';

class ImageUtils {
  ImageUtils._();

  static Future<Uint8List> compressBytes(Uint8List bytes) async {
    if (kIsWeb) return bytes;

    try {
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        quality: AppConstants.imageQuality,
        minWidth: AppConstants.imageMaxWidth,
        minHeight: AppConstants.imageMaxWidth,
      );
      if (compressed.isEmpty) return bytes;
      return Uint8List.fromList(compressed);
    } catch (e) {
      return bytes;
    }
  }
}
