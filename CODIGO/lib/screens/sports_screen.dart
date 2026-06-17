import 'package:flutter/material.dart';
import '../services/api/sports_service.dart';
import '../services/supabase_manager.dart';
import '../models/equipo_favorito.dart';

class SportsScreen extends StatefulWidget {
  const SportsScreen({super.key});

  @override
  State<SportsScreen> createState() => _SportsScreenState();
}

class _SportsScreenState extends State<SportsScreen> {
  final SportsService _sportsService = SportsService(apiKey: '3'); // TheSportsDB API v3
  final SupabaseManager _supabaseManager = SupabaseManager();

  List<dynamic> _teams = [];
  bool _isLoading = false;

  final List<String> _countries = [
    'Mexico', 'Spain', 'England', 'Italy', 'Germany', 'France', 'Argentina', 'Brazil'
  ];
  String _selectedCountry = 'Mexico'; // País por defecto

  @override
  void initState() {
    super.initState();
    _fetchTeams();
  }

  Future<void> _fetchTeams() async {
    setState(() => _isLoading = true);
    try {
      final teams = await _sportsService.fetchTeamsByCountry(_selectedCountry);
      setState(() {
        _teams = teams;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveTeam(dynamic team) async {
    final equipo = EquipoFavorito(
      nombreEquipo: team['strTeam'] ?? 'Desconocido',
      deporte: team['strSport'] ?? 'Soccer',
      liga: team['strLeague'],
      region: team['strCountry'],
      urlEscudo: team['strBadge'] ?? team['strTeamBadge'],
      usuarioId: '00000000-0000-0000-0000-000000000123',
    );

    try {
      await _supabaseManager.insertarEquipo(equipo);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Equipo guardado exitosamente'),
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

  Widget _buildTeamBadge(String? url) {
    if (url != null && url.isNotEmpty) {
      return Image.network(
        url,
        width: 80,
        height: 80,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.sports_soccer, size: 50, color: Colors.grey),
      );
    }
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(color: Colors.grey.shade200, shape: BoxShape.circle),
      child: const Icon(Icons.sports_soccer, size: 40, color: Colors.grey),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Equipos Deportivos')),
      backgroundColor: Colors.grey.shade100, // Fondo gris claro para resaltar tarjetas
      body: Column(
        children: [
          // Carrusel de países (Chips)
          Container(
            color: Colors.white,
            width: double.infinity,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                children: _countries.map((country) {
                  final isSelected = _selectedCountry == country;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        country,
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
                            _selectedCountry = country;
                            _fetchTeams();
                          });
                        }
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          
          // Lista de equipos
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Buscando equipos...', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : _teams.isEmpty
                    ? Center(
                        child: Text(
                          'No se encontraron equipos en $_selectedCountry.',
                          style: const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: _teams.length,
                        itemBuilder: (context, index) {
                          final team = _teams[index];
                          final String? coverImage = team['strFanart1'] ?? team['strBanner'] ?? team['strStadiumThumb'];
                          
                          return Card(
                            margin: const EdgeInsets.only(bottom: 16.0),
                            elevation: 2,
                            clipBehavior: Clip.antiAlias,
                            shadowColor: Colors.black.withOpacity(0.1),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Column(
                              children: [
                                // Imagen de Fondo (Estadio o Fanart)
                                if (coverImage != null && coverImage.isNotEmpty)
                                  Image.network(
                                    coverImage,
                                    height: 120,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                                  ),
                                  
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Row(
                                    children: [
                                      // Escudo del Equipo
                                      _buildTeamBadge(team['strBadge'] ?? team['strTeamBadge']),
                                      const SizedBox(width: 16),
                                      
                                      // Detalles del Equipo
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            // Nombre
                                            Text(
                                              team['strTeam'] ?? 'Sin nombre',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            
                                            // Liga
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Theme.of(context).colorScheme.primaryContainer,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                team['strLeague'] ?? 'Liga desconocida',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            
                                            // Deporte y País
                                            Row(
                                              children: [
                                                Icon(Icons.sports, size: 14, color: Colors.grey.shade600),
                                                const SizedBox(width: 4),
                                                Text(
                                                  team['strSport'] ?? 'Soccer',
                                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                                ),
                                                const SizedBox(width: 12),
                                                Icon(Icons.public, size: 14, color: Colors.grey.shade600),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    team['strCountry'] ?? 'Desconocido',
                                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      
                                      // Botón Favorito
                                      IconButton(
                                        icon: const Icon(Icons.star_border, size: 28),
                                        color: Theme.of(context).colorScheme.primary,
                                        onPressed: () => _saveTeam(team),
                                      ),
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
