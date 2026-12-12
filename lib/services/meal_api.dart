import 'dart:convert';
import 'dart:io';

import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  final HttpClient _client;

  MealApi({HttpClient? client}) : _client = client ?? HttpClient();

  Future<_ApiResponse> _get(Uri uri) async {
    final request = await _client.getUrl(uri);
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    return _ApiResponse(response.statusCode, body);
  }

  Future<List<T>> _getList<T>(
    String path,
    String listKey,
    T Function(Map<String, dynamic> json) parser,
  ) async {
    final response = await _get(Uri.parse('$baseUrl$path'));
    if (response.statusCode != 200) {
      throw Exception(
        'Request failed with HTTP ${response.statusCode}. Check your connection.',
      );
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rawList = decoded[listKey] as List?;
    if (rawList == null) return <T>[];
    return rawList
        .map((item) => parser(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<List<T>> _getUriList<T>(
    Uri uri,
    String listKey,
    T Function(Map<String, dynamic> json) parser,
  ) async {
    final response = await _get(uri);
    if (response.statusCode != 200) {
      throw Exception(
        'Request failed with HTTP ${response.statusCode}. Check your connection.',
      );
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rawList = decoded[listKey] as List?;
    if (rawList == null) return <T>[];
    return rawList
        .map((item) => parser(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<List<Category>> fetchCategories() =>
      _getList<Category>('/categories.php', 'categories', Category.fromJson);

  Future<List<Meal>> fetchMealsByCategory(String categoryName) {
    final uri = Uri.parse('$baseUrl/filter.php')
        .replace(queryParameters: {'c': categoryName});
    return _getUriList(uri, 'meals', Meal.fromJson);
  }

  Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse('$baseUrl/search.php')
        .replace(queryParameters: {'s': query.trim()});
    return _getUriList(uri, 'meals', Meal.fromJson);
  }

  Future<Meal?> fetchMealDetail(String mealId) async {
    final uri = Uri.parse('$baseUrl/lookup.php')
        .replace(queryParameters: {'i': mealId});
    final response = await _get(uri);
    if (response.statusCode != 200) {
      throw Exception(
        'Request failed with HTTP ${response.statusCode}. Check your connection.',
      );
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rawList = decoded['meals'] as List?;
    if (rawList == null || rawList.isEmpty) return null;
    return Meal.fromJson(rawList.first as Map<String, dynamic>);
  }

  Future<Meal?> fetchRandomMeal() async {
    final response = await _get(Uri.parse('$baseUrl/random.php'));
    if (response.statusCode != 200) {
      throw Exception(
        'Request failed with HTTP ${response.statusCode}. Check your connection.',
      );
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final rawList = decoded['meals'] as List?;
    if (rawList == null || rawList.isEmpty) return null;
    return Meal.fromJson(rawList.first as Map<String, dynamic>);
  }
}

class _ApiResponse {
  final int statusCode;
  final String body;

  const _ApiResponse(this.statusCode, this.body);
}
