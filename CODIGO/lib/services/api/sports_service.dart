import 'dart:convert';
import 'package:http/http.dart' as http;

class SportsService {
  final String apiKey; 
  final String _baseUrl = 'https://www.thesportsdb.com/api/v1/json';

  SportsService({required this.apiKey});

  Future<List<dynamic>> fetchTeamsByCountry(String country) async {
    final url = Uri.parse('$_baseUrl/$apiKey/search_all_teams.php?s=Soccer&c=$country');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['teams'] ?? [];
    } else {
      throw Exception('Error al cargar equipos: ${response.statusCode}');
    }
  }
}
