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
    XFile? picked;
    try {
      picked = await picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2048,
        maxHeight: 2048,
      );
    } catch (e) {
      debugPrint('Image pick failed: $e');
      rethrow;
    }

    if (picked == null) return null;
    if (!context.mounted) return null;

    // Web: use picked image directly (cropper.js is unreliable with blob URLs).
    if (kIsWeb) {
      final bytes = await picked.readAsBytes();
      return PickedImage(bytes: bytes, path: picked.path);
    }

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
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: 'Crop Food Image'),
      ];

      final cropped = await ImageCropper().cropImage(
        sourcePath: file.path,
        uiSettings: uiSettings,
      );

      if (cropped != null) {
        final bytes = await cropped.readAsBytes();
        return PickedImage(bytes: bytes, path: cropped.path);
      }

      // User closed the crop screen without saving.
      return null;
    } catch (e) {
      debugPrint('Image crop failed, using original image: $e');
      final bytes = await file.readAsBytes();
      return PickedImage(bytes: bytes, path: file.path);
    }
  }
}
