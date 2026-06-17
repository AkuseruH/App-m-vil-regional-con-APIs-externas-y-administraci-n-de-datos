import 'package:flutter/material.dart';
import '../services/api/recipe_service.dart';
import '../services/supabase_manager.dart';
import '../models/receta_guardada.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final RecipeService _recipeService = RecipeService(apiKey: '1'); // TheMealDB API gratis
  final SupabaseManager _supabaseManager = SupabaseManager();

  List<dynamic> _recipes = [];
  bool _isLoading = false;

  final List<String> _areas = [
    'Mexican', 'Italian', 'Japanese', 'French', 'Indian', 'Spanish', 'Chinese', 'American'
  ];
  String _selectedArea = 'Mexican';

  @override
  void initState() {
    super.initState();
    _fetchRecipes();
  }

  Future<void> _fetchRecipes() async {
    setState(() => _isLoading = true);
    try {
      final recipes = await _recipeService.fetchRecipesByArea(_selectedArea);
      setState(() {
        _recipes = recipes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveRecipe(dynamic recipe) async {
    final receta = RecetaGuardada(
      nombreReceta: recipe['strMeal'] ?? 'Sin nombre',
      urlImagen: recipe['strMealThumb'],
      usuarioId: '00000000-0000-0000-0000-000000000123',
    );

    try {
      await _supabaseManager.insertarReceta(receta);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Receta guardada exitosamente'),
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

  void _showRecipeDetails(String idMeal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FutureBuilder<Map<String, dynamic>?>(
          future: _recipeService.fetchRecipeDetails(idMeal),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Container(
                height: MediaQuery.of(context).size.height * 0.5,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Obteniendo receta secreta...'),
                    ],
                  ),
                ),
              );
            }

            if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
              return Container(
                height: 300,
                color: Colors.white,
                child: const Center(child: Text('Error al cargar la receta.')),
              );
            }

            final recipe = snapshot.data!;
            
            // Extraer ingredientes
            List<String> ingredients = [];
            for (int i = 1; i <= 20; i++) {
              final ingredient = recipe['strIngredient$i'];
              final measure = recipe['strMeasure$i'];
              if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
                ingredients.add('${measure ?? ''} $ingredient'.trim());
              }
            }

            return Container(
              height: MediaQuery.of(context).size.height * 0.85, // 85% de la pantalla
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Botón de cerrar y Guardar
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            _saveRecipe(recipe);
                            Navigator.pop(context);
                          },
                          icon: const Icon(Icons.bookmark_add),
                          label: const Text('Guardar'),
                        ),
                      ],
                    ),
                  ),
                  
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Título
                          Text(
                            recipe['strMeal'] ?? '',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.2),
                          ),
                          const SizedBox(height: 8),
                          
                          // Etiquetas
                          Row(
                            children: [
                              Chip(label: Text(recipe['strArea'] ?? _selectedArea)),
                              const SizedBox(width: 8),
                              if (recipe['strCategory'] != null)
                                Chip(label: Text(recipe['strCategory'])),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Foto Grande
                          if (recipe['strMealThumb'] != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                recipe['strMealThumb'],
                                width: double.infinity,
                                height: 200,
                                fit: BoxFit.cover,
                              ),
                            ),
                          const SizedBox(height: 32),

                          // Ingredientes
                          const Text(
                            'Ingredientes',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.orange.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: ingredients.map((ing) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.check_circle, size: 16, color: Colors.orange),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(ing, style: const TextStyle(fontSize: 16))),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Preparación
                          const Text(
                            'Preparación',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            recipe['strInstructions'] ?? 'No hay instrucciones disponibles.',
                            style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recetas Tradicionales')),
      backgroundColor: Colors.grey.shade100,
      body: Column(
        children: [
          // Carrusel de regiones
          Container(
            color: Colors.white,
            width: double.infinity,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: _areas.map((area) {
                  final isSelected = _selectedArea == area;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        area,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.white : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: Theme.of(context).colorScheme.primary,
                      backgroundColor: Colors.grey.shade200,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedArea = area;
                            _fetchRecipes();
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Galería (Grid)
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _recipes.isEmpty
                    ? Center(child: Text('No hay recetas para $_selectedArea'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16.0),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 16.0,
                          mainAxisSpacing: 16.0,
                        ),
                        itemCount: _recipes.length,
                        itemBuilder: (context, index) {
                          final recipe = _recipes[index];
                          return GestureDetector(
                            onTap: () => _showRecipeDetails(recipe['idMeal']),
                            child: Card(
                              elevation: 4,
                              shadowColor: Colors.black.withOpacity(0.2),
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              child: Stack(
                                children: [
                                  // Imagen de fondo
                                  Positioned.fill(
                                    child: recipe['strMealThumb'] != null
                                        ? Image.network(recipe['strMealThumb'], fit: BoxFit.cover)
                                        : Container(color: Colors.grey.shade300),
                                  ),
                                  // Gradiente inferior para legibilidad
                                  Positioned.fill(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                                          begin: Alignment.center,
                                          end: Alignment.bottomCenter,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Nombre
                                  Positioned(
                                    bottom: 12,
                                    left: 12,
                                    right: 12,
                                    child: Text(
                                      recipe['strMeal'] ?? '',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        height: 1.2,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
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
