import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:p023/core/errors/app_exception.dart';
import 'package:p023/core/services/firebase_bootstrap.dart';
import 'package:p023/domain/entities/food_analysis.dart';

class AiVisionService {
  static const _foodPrompt = '''
You are a nutrition expert. Analyze this food image and estimate calories and macros.
Identify each visible food item separately.
Estimate realistic portion sizes in grams.
Calculate calories and macros per item and accurate totals.
If unsure, give your best reasonable estimate.
''';

  static final _foodAnalysisSchema = Schema.object(
    properties: {
      'foods': Schema.array(
        items: Schema.object(
          properties: {
            'name': Schema.string(),
            'portion_grams': Schema.number(),
            'calories': Schema.number(),
            'protein': Schema.number(),
            'carbs': Schema.number(),
            'fat': Schema.number(),
          },
        ),
      ),
      'total_calories': Schema.number(),
      'total_protein': Schema.number(),
      'total_carbs': Schema.number(),
      'total_fat': Schema.number(),
    },
  );

  GenerativeModel? _model;

  GenerativeModel get _generativeModel {
    return _model ??= FirebaseAI.googleAI().generativeModel(model: 'gemini-2.5-flash');
  }

  Future<FoodAnalysis> analyzeFoodImage(List<int> imageBytes) async {
    if (!FirebaseBootstrap.isAuthReady) {
      throw const AiException(
        'Firebase AI unavailable. Enable Anonymous sign-in in Firebase Console '
        '(Authentication → Sign-in method → Anonymous), then restart the app.',
      );
    }

    try {
      final response = await _generativeModel.generateContent(
        [
          Content.multi([
            TextPart(_foodPrompt),
            InlineDataPart('image/jpeg', Uint8List.fromList(imageBytes)),
          ]),
        ],
        generationConfig: GenerationConfig(
          temperature: 0.2,
          responseMimeType: 'application/json',
          responseSchema: _foodAnalysisSchema,
        ),
      );

      final text = response.text;
      if (text == null || text.isEmpty) {
        throw const AiException('No calorie analysis returned from Firebase AI');
      }

      return _parseAnalysis(text);
    } on AiException {
      rethrow;
    } catch (e) {
      throw AiException('Firebase AI error: $e');
    }
  }

  FoodAnalysis _parseAnalysis(String text) {
    var cleaned = text.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceAll(RegExp(r'^```json?\s*'), '');
      cleaned = cleaned.replaceAll(RegExp(r'\s*```$'), '');
    }

    try {
      final json = jsonDecode(cleaned) as Map<String, dynamic>;
      return FoodAnalysis.fromJson(json);
    } catch (e) {
      throw AiException('Failed to parse AI calorie response: $e');
    }
  }
}
