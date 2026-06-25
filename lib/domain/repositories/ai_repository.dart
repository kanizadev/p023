import 'dart:typed_data';

import 'package:p023/domain/entities/food_analysis.dart';

abstract class AiRepository {
  Future<FoodAnalysis> analyzeFoodImage(Uint8List imageBytes);
}
