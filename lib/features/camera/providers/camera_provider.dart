import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:p023/core/utils/image_utils.dart';
import 'package:p023/domain/entities/food_analysis.dart';
import 'package:p023/shared/providers/providers.dart';

enum CameraState { idle, analyzing, done, error }

class FoodScanState {
  const FoodScanState({
    this.imageFile,
    this.analysis,
    this.uploadedUrl,
    this.status = CameraState.idle,
    this.error,
  });

  final File? imageFile;
  final FoodAnalysis? analysis;
  final String? uploadedUrl;
  final CameraState status;
  final String? error;

  FoodScanState copyWith({
    File? imageFile,
    FoodAnalysis? analysis,
    String? uploadedUrl,
    CameraState? status,
    String? error,
  }) {
    return FoodScanState(
      imageFile: imageFile ?? this.imageFile,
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

  void setImage(File file) {
    state = FoodScanState(imageFile: file);
  }

  void reset() {
    state = const FoodScanState();
  }

  Future<void> analyzeImage() async {
    final file = state.imageFile;
    if (file == null) return;

    state = state.copyWith(status: CameraState.analyzing, error: null);

    try {
      final compressed = await ImageUtils.compressImage(file);
      final bytes = await ImageUtils.fileToBytes(compressed);

      final userId = ref.read(currentUserIdProvider);
      String? imageUrl;
      if (userId != null) {
        imageUrl = await ref
            .read(mealRepositoryProvider)
            .uploadMealImage(userId, compressed.path);
      }

      final analysis =
          await ref.read(aiRepositoryProvider).analyzeFoodImage(bytes);

      state = state.copyWith(
        analysis: analysis,
        uploadedUrl: imageUrl,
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
