import 'dart:convert';
import 'package:http/http.dart' as http;

class NewsService {
  final String apiKey;
  final String _baseUrl = 'https://newsapi.org/v2/top-headlines';

  NewsService({required this.apiKey});

  Future<List<dynamic>> fetchNewsByCategory(String category, {String country = 'us'}) async {
    Uri url;
    
    // NewsAPI no tiene categoría 'education' en top-headlines, usamos 'everything' con búsqueda
    if (category == 'education') {
      url = Uri.parse('https://newsapi.org/v2/everything?q=education&language=es&sortBy=publishedAt&apiKey=$apiKey');
    } else {
      url = Uri.parse('$_baseUrl?country=$country&category=$category&apiKey=$apiKey');
    }
    
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['articles'] ?? [];
    } else {
      throw Exception('Error al cargar noticias: ${response.statusCode}');
    }
  }
}
