import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class ApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  static Future<List<Category>> fetchCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/categories.php'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List list = data['categories'];
      return list.map((e) => Category.fromJson(e)).toList();
    }
    throw Exception('Failed to load categories');
  }

  static Future<List<Meal>> fetchMealsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$baseUrl/filter.php?c=$category'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List list = data['meals'] ?? [];
      return list.map((e) => Meal.fromJson(e)).toList();
    }
    throw Exception('Failed to load meals');
  }

  static Future<List<Meal>> searchMeals(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/search.php?s=$query'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List? list = data['meals'];
      if (list == null) return [];
      return list.map((e) => Meal.fromJson(e)).toList();
    }
    throw Exception('Failed to search meals');
  }

  static Future<MealDetail> fetchMealDetail(String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/lookup.php?i=$id'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final Map<String, dynamic> meal = data['meals'][0];
      return MealDetail.fromJson(meal);
    }
    throw Exception('Failed to load meal detail');
  }

  static Future<MealDetail> fetchRandomMeal() async {
    final response = await http.get(
      Uri.parse('$baseUrl/random.php'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final Map<String, dynamic> meal = data['meals'][0];
      return MealDetail.fromJson(meal);
    }
    throw Exception('Failed to load random meal');
  }
}
