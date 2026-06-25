import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/utils/image_utils.dart';
import 'package:p023/domain/entities/food_analysis.dart';
import 'package:p023/shared/providers/providers.dart';

enum CameraState { idle, analyzing, done, error }

class FoodScanState {
  const FoodScanState({
    this.imageBytes,
    this.imagePath,
    this.analysis,
    this.uploadedUrl,
    this.status = CameraState.idle,
    this.error,
  });

  final Uint8List? imageBytes;
  final String? imagePath;
  final FoodAnalysis? analysis;
  final String? uploadedUrl;
  final CameraState status;
  final String? error;

  FoodScanState copyWith({
    Uint8List? imageBytes,
    String? imagePath,
    FoodAnalysis? analysis,
    String? uploadedUrl,
    CameraState? status,
    String? error,
  }) {
    return FoodScanState(
      imageBytes: imageBytes ?? this.imageBytes,
      imagePath: imagePath ?? this.imagePath,
      analysis: analysis ?? this.analysis,
      uploadedUrl: uploadedUrl ?? this.uploadedUrl,
      status: status ?? this.status,
      error: error,
    );
  }
}

final foodScanProvider =
    NotifierProvider<FoodScanNotifier, FoodScanState>(FoodScanNotifier.new);

class FoodScanNotifier extends Notifier<FoodScanState> {
  @override
  FoodScanState build() => const FoodScanState();

  void setImage({required Uint8List bytes, required String path}) {
    state = FoodScanState(imageBytes: bytes, imagePath: path);
  }

  void reset() {
    state = const FoodScanState();
  }

  Future<void> analyzeImage() async {
    final bytes = state.imageBytes;
    if (bytes == null) return;

    state = state.copyWith(status: CameraState.analyzing, error: null);

    try {
      final compressed = await ImageUtils.compressBytes(bytes);
      final userId = ref.read(currentUserIdProvider);
      final imagePath = state.imagePath ?? '';

      final imageUrl = imagePath.isNotEmpty
          ? await ref
              .read(mealRepositoryProvider)
              .uploadMealImage(userId, imagePath)
          : '';

      final analysis =
          await ref.read(aiRepositoryProvider).analyzeFoodImage(compressed);

      state = state.copyWith(
        analysis: analysis,
        uploadedUrl: imageUrl.isNotEmpty ? imageUrl : imagePath,
        status: CameraState.done,
      );
    } catch (e) {
      state = state.copyWith(
        status: CameraState.error,
        error: e.toString(),
      );
    }
  }

  void updateAnalysis(FoodAnalysis analysis) {
    state = state.copyWith(analysis: analysis);
  }
}
