import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:p023/core/theme/app_colors.dart';
import 'package:p023/core/utils/platform_image_helper.dart';
import 'package:p023/features/camera/providers/camera_provider.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  bool _isProcessing = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      final result = await PlatformImageHelper.pickAndCrop(
        context,
        source: source,
      );
      if (result == null || !mounted) return;

      ref.read(foodScanProvider.notifier).setImage(
            bytes: result.bytes,
            path: result.path,
          );
      context.push('/analysis');
    } catch (e) {
      if (mounted) {
        final message = e.toString().contains('permission')
            ? 'Camera or photo permission denied. Allow access in browser/device settings.'
            : 'Failed to pick image: $e';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(foodScanProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Calorie Scan')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: scanState.imageBytes != null
                  ? _ImagePreview(bytes: scanState.imageBytes!)
                  : _ScanPrompt(isWeb: kIsWeb),
            ),
            if (_isProcessing)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: LinearProgressIndicator(),
              ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isProcessing
                  ? null
                  : () => _pickImage(ImageSource.camera),
              icon: const Icon(Icons.camera_alt),
              label: Text(kIsWeb ? 'Take Photo' : 'Open Camera'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isProcessing
                  ? null
                  : () => _pickImage(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose from Gallery'),
            ),
            if (scanState.imageBytes != null) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => ref.read(foodScanProvider.notifier).reset(),
                icon: const Icon(Icons.refresh),
                label: const Text('Choose Different Image'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScanPrompt extends StatelessWidget {
  const _ScanPrompt({required this.isWeb});
  final bool isWeb;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.sageTint100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.restaurant, size: 64, color: AppColors.primaryDark),
          const SizedBox(height: 16),
          Text(
            isWeb ? 'Upload a food photo' : 'Capture or upload food',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            isWeb
                ? 'Take a photo and AI will count the calories.'
                : 'Take a clear photo — AI detects food and counts calories.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.bytes});
  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.memory(bytes, fit: BoxFit.cover, width: double.infinity),
    );
  }
}
