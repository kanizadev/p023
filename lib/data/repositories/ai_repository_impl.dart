import 'dart:typed_data';

import 'package:p023/data/datasources/remote/ai_vision_service.dart';
import 'package:p023/domain/entities/food_analysis.dart';
import 'package:p023/domain/repositories/ai_repository.dart';

class AiRepositoryImpl implements AiRepository {
  AiRepositoryImpl(this._service);

  final AiVisionService _service;

  @override
  Future<FoodAnalysis> analyzeFoodImage(Uint8List imageBytes) =>
      _service.analyzeFoodImage(imageBytes);
}
