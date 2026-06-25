import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:p023/core/config/app_config.dart';
import 'package:p023/core/errors/app_exception.dart';
import 'package:p023/domain/entities/food_analysis.dart';

class AiVisionService {
  static const _foodPrompt = '''
Analyze this food image and return ONLY valid JSON with this exact structure:
{
  "foods": [
    {
      "name": "Food name",
      "portion_grams": 150,
      "calories": 248,
      "protein": 46,
      "carbs": 0,
      "fat": 5
    }
  ],
  "total_calories": 248,
  "total_protein": 46,
  "total_carbs": 0,
  "total_fat": 5
}
Estimate portion sizes and nutrition realistically. Return only JSON, no markdown.
''';

  Future<FoodAnalysis> analyzeFoodImage(List<int> imageBytes) async {
    if (AppConfig.aiProvider == 'openai') {
      return _analyzeWithOpenAi(imageBytes);
    }
    return _analyzeWithGemini(imageBytes);
  }

  Future<FoodAnalysis> _analyzeWithGemini(List<int> imageBytes) async {
    final apiKey = AppConfig.geminiApiKey;
    if (apiKey.isEmpty) {
      throw const AiException('Gemini API key not configured');
    }

    final base64Image = base64Encode(imageBytes);
    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey',
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': _foodPrompt},
              {
                'inline_data': {
                  'mime_type': 'image/jpeg',
                  'data': base64Image,
                },
              },
            ],
          },
        ],
        'generationConfig': {'temperature': 0.2},
      }),
    );

    if (response.statusCode != 200) {
      throw AiException('Gemini API error: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final text = data['candidates']?[0]?['content']?['parts']?[0]?['text']
        as String?;
    if (text == null) {
      throw const AiException('No analysis returned from Gemini');
    }

    return _parseAnalysis(text);
  }

  Future<FoodAnalysis> _analyzeWithOpenAi(List<int> imageBytes) async {
    final apiKey = AppConfig.openAiApiKey;
    if (apiKey.isEmpty) {
      throw const AiException('OpenAI API key not configured');
    }

    final base64Image = base64Encode(imageBytes);
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'gpt-4o-mini',
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': _foodPrompt},
              {
                'type': 'image_url',
                'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
              },
            ],
          },
        ],
        'max_tokens': 1000,
      }),
    );

    if (response.statusCode != 200) {
      throw AiException('OpenAI API error: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final text = data['choices']?[0]?['message']?['content'] as String?;
    if (text == null) {
      throw const AiException('No analysis returned from OpenAI');
    }

    return _parseAnalysis(text);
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
      throw AiException('Failed to parse AI response: $e');
    }
  }
}
