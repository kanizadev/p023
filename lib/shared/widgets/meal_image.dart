import 'package:flutter/material.dart';
import 'package:p023/core/theme/app_colors.dart';

import 'meal_image_local_io.dart'
    if (dart.library.html) 'meal_image_local.dart' as local;

class MealImage extends StatelessWidget {
  const MealImage({
    super.key,
    required this.imageUrl,
    this.width = 56,
    this.height = 56,
    this.borderRadius = 12,
  });

  final String? imageUrl;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _placeholder();
    }

    final url = imageUrl!;
    if (url.startsWith('http://') ||
        url.startsWith('https://') ||
        url.startsWith('blob:')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.network(
          url,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: local.buildLocalFileImage(
        path: url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        fallback: _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: const Icon(Icons.restaurant, color: AppColors.primary),
    );
  }
}
