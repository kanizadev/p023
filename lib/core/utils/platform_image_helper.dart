import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:p023/core/theme/app_colors.dart';

class PickedImage {
  const PickedImage({required this.bytes, required this.path});

  final Uint8List bytes;
  final String path;
}

class PlatformImageHelper {
  PlatformImageHelper._();

  static Future<PickedImage?> pickAndCrop(
    BuildContext context, {
    required ImageSource source,
  }) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 90);
    if (picked == null) return null;
    if (!context.mounted) return null;

    return cropPickedFile(context, picked);
  }

  static Future<PickedImage?> cropPickedFile(
    BuildContext context,
    XFile file,
  ) async {
    try {
      final uiSettings = <PlatformUiSettings>[
        AndroidUiSettings(
          toolbarTitle: 'Crop Food Image',
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: Colors.white,
        ),
        IOSUiSettings(title: 'Crop Food Image'),
        WebUiSettings(
          context: context,
          presentStyle: WebPresentStyle.dialog,
          size: const CropperSize(width: 520, height: 520),
        ),
      ];

      final cropped = await ImageCropper().cropImage(
        sourcePath: file.path,
        uiSettings: uiSettings,
      );

      if (cropped != null) {
        final bytes = await cropped.readAsBytes();
        return PickedImage(bytes: bytes, path: cropped.path);
      }
    } catch (e) {
      debugPrint('Image crop failed, using original image: $e');
    }

    // Web fallback: use picked image without cropping.
    if (kIsWeb) {
      final bytes = await file.readAsBytes();
      return PickedImage(bytes: bytes, path: file.path);
    }

    return null;
  }
}
