import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api/news_service.dart';
import '../services/supabase_manager.dart';
import '../models/noticia_favorita.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final NewsService _newsService = NewsService(apiKey: 'cc5ac6479e34488b9b81bae0dbc4fa7c');
  final SupabaseManager _supabaseManager = SupabaseManager();
  
  // Categorías traducidas
  final List<Map<String, String>> _categories = [
    {'id': 'technology', 'name': 'Tecnología'},
    {'id': 'health', 'name': 'Salud'},
    {'id': 'sports', 'name': 'Deportes'},
    {'id': 'education', 'name': 'Educación'},
    {'id': 'science', 'name': 'Ciencia'},
    {'id': 'entertainment', 'name': 'Entretenimiento'},
  ];
  String _selectedCategory = 'technology';
  
  List<dynamic> _news = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  Future<void> _fetchNews() async {
    setState(() => _isLoading = true);
    try {
      final articles = await _newsService.fetchNewsByCategory(_selectedCategory);
      setState(() {
        _news = articles;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveNews(dynamic article) async {
    final noticia = NoticiaFavorita(
      titulo: article['title'] ?? 'Sin título',
      fuente: article['source']['name'] ?? 'Desconocida',
      urlNoticia: article['url'] ?? '',
      fechaPublicacion: article['publishedAt'] != null ? DateTime.parse(article['publishedAt']) : null,
      usuarioId: '00000000-0000-0000-0000-000000000123',
    );

    try {
      await _supabaseManager.insertarNoticia(noticia);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Noticia guardada en favoritos'),
            backgroundColor: Color(0xFF4F378A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'Fecha desconocida';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMM yyyy').format(date);
    } catch (e) {
      return 'Fecha desconocida';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Noticias')),
      body: Column(
        children: [
          // Selector de categorías
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat['id'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(
                      cat['name']!,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: Theme.of(context).colorScheme.primary,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategory = cat['id']!;
                          _fetchNews();
                        });
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          
          // Lista de noticias
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _news.isEmpty
                    ? const Center(child: Text('No se encontraron noticias.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: _news.length,
                        itemBuilder: (context, index) {
                          final article = _news[index];
                          
                          // Ignorar artículos borrados o sin título (muy común en NewsAPI)
                          if (article['title'] == null || article['title'] == '[Removed]') {
                            return const SizedBox.shrink();
                          }

                          return Card(
                            margin: const EdgeInsets.only(bottom: 24.0),
                            clipBehavior: Clip.antiAlias,
                            elevation: 4,
                            shadowColor: Colors.black.withOpacity(0.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Banner Image
                                if (article['urlToImage'] != null)
                                  Stack(
                                    children: [
                                      Image.network(
                                        article['urlToImage'],
                                        height: 200,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            height: 200,
                                            color: Colors.grey.shade200,
                                            child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                                          );
                                        },
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: CircleAvatar(
                                          backgroundColor: Colors.white.withOpacity(0.8),
                                          child: IconButton(
                                            icon: Icon(Icons.bookmark_add, color: Theme.of(context).colorScheme.primary),
                                            onPressed: () => _saveNews(article),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                
                                // Content
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Fuente y Fecha
                                      Row(
                                        children: [
                                          Icon(Icons.source, size: 16, color: Colors.grey.shade600),
                                          const SizedBox(width: 4),
                                          Text(
                                            article['source']?['name'] ?? 'Fuente desconocida',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.grey.shade700,
                                              fontSize: 12,
                                            ),
                                          ),
                                          const Text('  •  ', style: TextStyle(color: Colors.grey)),
                                          Text(
                                            _formatDate(article['publishedAt']),
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      
                                      // Título
                                      Text(
                                        article['title'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          height: 1.3,
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      
                                      const SizedBox(height: 8),
                                      
                                      // Detalle / Descripción
                                      if (article['description'] != null && article['description'].toString().isNotEmpty)
                                        Text(
                                          article['description'],
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey.shade800,
                                            height: 1.4,
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        
                                      if (article['urlToImage'] == null)
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton.icon(
                                            onPressed: () => _saveNews(article),
                                            icon: const Icon(Icons.bookmark_add),
                                            label: const Text('Guardar'),
                                          ),
                                        )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
