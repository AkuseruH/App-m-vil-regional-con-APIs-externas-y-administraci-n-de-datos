import 'dart:convert';
import 'package:http/http.dart' as http;

class RecipeService {
  final String apiKey;
  final String _baseUrl = 'https://www.themealdb.com/api/json/v1';

  RecipeService({required this.apiKey});

  Future<List<dynamic>> fetchRecipesByArea(String area) async {
    final url = Uri.parse('$_baseUrl/$apiKey/filter.php?a=$area');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['meals'] ?? [];
    } else {
      throw Exception('Error al cargar recetas: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>?> fetchRecipeDetails(String idMeal) async {
    final url = Uri.parse('$_baseUrl/$apiKey/lookup.php?i=$idMeal');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final meals = data['meals'] as List<dynamic>?;
      if (meals != null && meals.isNotEmpty) {
        return meals[0] as Map<String, dynamic>;
      }
      return null;
    } else {
      throw Exception('Error al cargar detalle de receta: ${response.statusCode}');
    }
  }
}
