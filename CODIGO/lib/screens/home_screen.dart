import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'weather_screen.dart';
import 'news_screen.dart';
import 'sports_screen.dart';
import 'recipes_screen.dart';
import 'saved_records_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días';
    if (hour < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  Widget _buildDashboardCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Color color,
    required Widget targetScreen,
  }) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => targetScreen)),
      child: Card(
        elevation: 4,
        shadowColor: color.withOpacity(0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 32),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // locale: 'es' requeriría inicializar Intl, usamos uno genérico si no configuramos idioma globalmente
    final dateFormatted = DateFormat('dd MMM yyyy').format(now);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Mi App Modular', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF4F378A)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.apps, color: Colors.white, size: 48),
                  SizedBox(height: 12),
                  Text('Mi App Modular', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            ListTile(leading: const Icon(Icons.home), title: const Text('Inicio'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.cloud), title: const Text('Clima por GPS'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const WeatherScreen())); }),
            ListTile(leading: const Icon(Icons.article), title: const Text('Noticias'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const NewsScreen())); }),
            ListTile(leading: const Icon(Icons.sports_soccer), title: const Text('Equipos Deportivos'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const SportsScreen())); }),
            ListTile(leading: const Icon(Icons.restaurant_menu), title: const Text('Recetas'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const RecipesScreen())); }),
            const Divider(),
            ListTile(leading: const Icon(Icons.save), title: const Text('Registros Guardados'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (context) => const SavedRecordsScreen())); }),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Saludo y Fecha
              Text(
                dateFormatted,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '${_getGreeting()}, Axel!',
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, height: 1.1),
              ),
              const SizedBox(height: 8),
              Text(
                '¿Qué te gustaría explorar hoy?',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 32),
              
              // Dashboard Grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.9,
                  children: [
                    _buildDashboardCard(
                      context: context,
                      title: 'Clima\nLocal',
                      icon: Icons.cloud_outlined,
                      color: Colors.blue.shade400,
                      targetScreen: const WeatherScreen(),
                    ),
                    _buildDashboardCard(
                      context: context,
                      title: 'Noticias\nGlobales',
                      icon: Icons.article_outlined,
                      color: const Color(0xFF4F378A), // Indigo
                      targetScreen: const NewsScreen(),
                    ),
                    _buildDashboardCard(
                      context: context,
                      title: 'Equipos\nDeportivos',
                      icon: Icons.sports_soccer,
                      color: Colors.teal.shade500,
                      targetScreen: const SportsScreen(),
                    ),
                    _buildDashboardCard(
                      context: context,
                      title: 'Recetas\nTradicionales',
                      icon: Icons.restaurant_menu,
                      color: Colors.deepOrange.shade400,
                      targetScreen: const RecipesScreen(),
                    ),
                  ],
                ),
              ),
              
              // Banner inferior para favoritos
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SavedRecordsScreen())),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.bookmark, color: Colors.white, size: 32),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Registros Guardados', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('Tus noticias y equipos favoritos', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
