import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:p023/core/config/app_config.dart';
import 'package:p023/core/errors/app_exception.dart';
import 'package:p023/domain/entities/fatsecret_food.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FatSecretApiService {
  String? _accessToken;
  DateTime? _tokenExpiry;

  Future<List<FatSecretFood>> searchFoods(String query) async {
    if (query.trim().isEmpty) return [];

    if (AppConfig.isSupabaseConfigured) {
      return _searchViaSupabase(query);
    }

    final data = await _apiRequest({
      'method': 'foods.search',
      'search_expression': query.trim(),
      'max_results': '20',
      'format': 'json',
    });

    return _parseSearchResults(data);
  }

  Future<FatSecretFood> getFood(String foodId) async {
    if (AppConfig.isSupabaseConfigured) {
      return _getFoodViaSupabase(foodId);
    }

    final data = await _apiRequest({
      'method': 'food.get.v4',
      'food_id': foodId,
      'format': 'json',
    });

    final food = _parseFoodDetail(data);
    if (food == null) {
      throw const FatSecretException('Food details not found');
    }
    return food;
  }

  Future<List<FatSecretFood>> _searchViaSupabase(String query) async {
    final response = await Supabase.instance.client.functions.invoke(
      'fatsecret',
      body: {'action': 'search', 'query': query.trim()},
    );

    return _unwrapProxyResponse(response.data, (data) {
      return _parseSearchResults(data as Map<String, dynamic>);
    });
  }

  Future<FatSecretFood> _getFoodViaSupabase(String foodId) async {
    final response = await Supabase.instance.client.functions.invoke(
      'fatsecret',
      body: {'action': 'getFood', 'foodId': foodId},
    );

    return _unwrapProxyResponse(response.data, (data) {
      final food = _parseFoodDetail(data as Map<String, dynamic>);
      if (food == null) {
        throw const FatSecretException('Food details not found');
      }
      return food;
    });
  }

  T _unwrapProxyResponse<T>(dynamic data, T Function(dynamic json) parser) {
    if (data == null) {
      throw const FatSecretException('No response from FatSecret proxy');
    }
    if (data is Map && data.containsKey('error')) {
      throw FatSecretException(data['error']?.toString() ?? 'Proxy error');
    }
    return parser(data);
  }

  Future<Map<String, dynamic>> _apiRequest(Map<String, String> params) async {
    if (!AppConfig.isFatSecretConfigured) {
      throw const FatSecretException(
        'FatSecret not configured. Add FATSECRET_CLIENT_ID and '
        'FATSECRET_CLIENT_SECRET to your .env file.',
      );
    }

    final token = await _getAccessToken();
    final response = await http.post(
      Uri.parse('https://platform.fatsecret.com/rest/server.api'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: params.entries
          .map((e) =>
              '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
          .join('&'),
    );

    if (response.statusCode != 200) {
      throw FatSecretException(
        'FatSecret API error (${response.statusCode}): ${response.body}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data.containsKey('error')) {
      final error = data['error'];
      final message = error is Map
          ? error['message']?.toString() ?? 'FatSecret API error'
          : error.toString();
      throw FatSecretException(message);
    }

    return data;
  }

  Future<String> _getAccessToken() async {
    if (_accessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken!;
    }

    final credentials = base64Encode(
      utf8.encode(
        '${AppConfig.fatSecretClientId}:${AppConfig.fatSecretClientSecret}',
      ),
    );

    final response = await http.post(
      Uri.parse('https://oauth.fatsecret.com/connect/token'),
      headers: {
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: 'grant_type=client_credentials&scope=basic',
    );

    if (response.statusCode != 200) {
      throw FatSecretException(
        'FatSecret auth failed (${response.statusCode}). '
        'Whitelist your IP at platform.fatsecret.com or use the Supabase proxy.',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final token = data['access_token'] as String?;
    final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 86400;

    if (token == null) {
      throw const FatSecretException('FatSecret returned no access token');
    }

    _accessToken = token;
    _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn - 60));
    return token;
  }

  List<FatSecretFood> _parseSearchResults(Map<String, dynamic> data) {
    final foodsNode = data['foods'];
    if (foodsNode == null) return [];

    final rawFoods = foodsNode is Map ? foodsNode['food'] : null;
    if (rawFoods == null) return [];

    final items = rawFoods is List ? rawFoods : [rawFoods];
    return items.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      return FatSecretFood(
        foodId: map['food_id']?.toString() ?? '',
        name: map['food_name']?.toString() ?? 'Unknown',
        brandName: map['brand_name']?.toString(),
        description: map['food_description']?.toString(),
      );
    }).where((food) => food.foodId.isNotEmpty).toList();
  }

  FatSecretFood? _parseFoodDetail(Map<String, dynamic> data) {
    final foodNode = data['food'];
    if (foodNode is! Map) return null;

    final map = Map<String, dynamic>.from(foodNode);
    final servingsNode = map['servings'];
    final rawServings =
        servingsNode is Map ? servingsNode['serving'] : null;
    final servingItems =
        rawServings == null ? <dynamic>[] : (rawServings is List ? rawServings : [rawServings]);

    final servings = servingItems.map((item) {
      final serving = Map<String, dynamic>.from(item as Map);
      final metricAmount =
          double.tryParse(serving['metric_serving_amount']?.toString() ?? '') ??
              0;
      return FatSecretServing(
        servingId: serving['serving_id']?.toString() ?? '',
        description: serving['serving_description']?.toString() ?? 'Serving',
        grams: metricAmount,
        calories: _toDouble(serving['calories']),
        protein: _toDouble(serving['protein']),
        carbs: _toDouble(serving['carbohydrate']),
        fat: _toDouble(serving['fat']),
        isDefault: serving['is_default']?.toString() == '1',
      );
    }).toList();

    return FatSecretFood(
      foodId: map['food_id']?.toString() ?? '',
      name: map['food_name']?.toString() ?? 'Unknown',
      brandName: map['brand_name']?.toString(),
      description: map['food_description']?.toString(),
      servings: servings,
    );
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0;
    return double.tryParse(value.toString()) ?? 0;
  }

  @visibleForTesting
  List<FatSecretFood> parseSearchResultsForTest(Map<String, dynamic> data) =>
      _parseSearchResults(data);

  @visibleForTesting
  FatSecretFood? parseFoodDetailForTest(Map<String, dynamic> data) =>
      _parseFoodDetail(data);
}

class FatSecretException extends AppException {
  const FatSecretException(super.message, {super.code});
}
