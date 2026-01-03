import 'dart:convert';
import 'package:http/http.dart' as http;
import 'recipe.dart';

class RecipeService {
  // Change this URL based on where you're running the app:
  // - Android Emulator: 'http://10.0.2.2:8080'
  // - iOS Simulator: 'http://localhost:8080'
  // - Windows/Web/Desktop: 'http://localhost:8080'
  // - Real Device: 'http://<your-computer-ip>:8080'
  static const String baseUrl = 'http://localhost:8080';

  // Fetch all recipes from backend
  static Future<List<Recipe>> fetchRecipes() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/recipes'));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Recipe.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load recipes');
      }
    } catch (e) {
      print('Error fetching recipes: $e');
      return [];
    }
  }

  // Add a new recipe to backend
  static Future<bool> addRecipe(Recipe recipe) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/recipes'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(recipe.toJson()),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error adding recipe: $e');
      return false;
    }
  }

  // Delete a recipe from backend
  static Future<bool> deleteRecipe(String id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/recipes/$id'));
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting recipe: $e');
      return false;
    }
  }
}
