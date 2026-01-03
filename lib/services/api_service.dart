import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/meal.dart';
import '../models/category.dart';

class ApiService {
  static const String baseUrl = 'https://meal-db-sandy.vercel.app';
  // Generate a unique GUID for the student - you can change this to your own GUID
  // GUID must be in proper format with hyphens: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
  static const String dbName = 'd443dd4e-ac1d-4d5e-9885-cf05682f0ab9';

  Map<String, String> get headers => {'X-DB-NAME': dbName};

  // Fetch all meals
  Future<List<Meal>> fetchMeals() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/meals'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Meal.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load meals: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load meals: $e');
    }
  }

  // Fetch popular meals (first 10 meals)
  Future<List<Meal>> fetchPopularMeals() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/meals?_limit=10'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Meal.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load popular meals: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load popular meals: $e');
    }
  }

  // Get random meal
  Future<Meal?> fetchRandomMeal() async {
    try {
      final meals = await fetchMeals();
      if (meals.isNotEmpty) {
        final random = Random();
        return meals[random.nextInt(meals.length)];
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load random meal: $e');
    }
  }

  // Fetch all categories
  Future<List<Category>> fetchCategories() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  // Fetch meals by category
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/meals?strCategory=$category'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Meal.fromJson(json)).toList();
      } else {
        throw Exception(
          'Failed to load meals by category: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to load meals by category: $e');
    }
  }

  // Fetch meals by area
  Future<List<Meal>> fetchMealsByArea(String area) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/meals?strArea=$area'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Meal.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load meals by area: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load meals by area: $e');
    }
  }

  // Get unique areas from meals
  Future<List<String>> fetchAreas() async {
    try {
      final meals = await fetchMeals();
      final areas = meals
          .where((meal) => meal.area != null && meal.area!.isNotEmpty)
          .map((meal) => meal.area!)
          .toSet()
          .toList();
      areas.sort();
      return areas;
    } catch (e) {
      throw Exception('Failed to load areas: $e');
    }
  }

  // Fetch single meal by ID
  Future<Meal?> fetchMealById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/meals/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Meal.fromJson(data);
      } else {
        throw Exception('Failed to load meal: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load meal: $e');
    }
  }

  // Search meals
  Future<List<Meal>> searchMeals(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/meals?q=$query'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Meal.fromJson(json)).toList();
      } else {
        throw Exception('Failed to search meals: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to search meals: $e');
    }
  }
}
