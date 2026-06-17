import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api/weather_service.dart';
import '../services/supabase_manager.dart';
import '../models/ciudad_consultada.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  // Asegúrate de reemplazar la API Key por la tuya.
  final WeatherService _weatherService = WeatherService(apiKey: '0261d9d70467b23831ae4927e5ee1a84'); 
  final SupabaseManager _supabaseManager = SupabaseManager();
  
  bool _isLoading = true;
  Map<String, dynamic>? _weatherData;
  String? _errorMessage;

  // Coordenadas reales
  double? lat;
  double? lon;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Los servicios de GPS están apagados. Por favor, enciéndelos.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Permisos de ubicación denegados.');
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return Future.error('Permisos bloqueados permanentemente por el dispositivo.');
    } 

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final position = await _determinePosition();
      lat = position.latitude;
      lon = position.longitude;

      final data = await _weatherService.fetchWeather(lat!, lon!);
      setState(() {
        _weatherData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _saveCity() async {
    if (_weatherData == null) return;
    
    final ciudad = CiudadConsultada(
      nombreCiudad: _weatherData!['name'],
      pais: _weatherData!['sys']['country'],
      latitud: lat,
      longitud: lon,
      usuarioId: '00000000-0000-0000-0000-000000000123',
    );

    try {
      await _supabaseManager.insertarCiudad(ciudad);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ubicación guardada en tus registros', style: TextStyle(color: Colors.white)),
            backgroundColor: Color(0xFF4F378A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- Lógica Visual de Íconos ---
  IconData _getWeatherIcon(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains('clear')) return Icons.wb_sunny_rounded;
    if (condition.contains('cloud')) return Icons.cloud_rounded;
    if (condition.contains('rain')) return Icons.grain_rounded;
    if (condition.contains('storm') || condition.contains('thunder')) return Icons.flash_on_rounded;
    if (condition.contains('snow')) return Icons.ac_unit_rounded;
    return Icons.wb_cloudy_rounded;
  }

  Color _getWeatherColor(String condition) {
    condition = condition.toLowerCase();
    if (condition.contains('clear')) return Colors.orange;
    if (condition.contains('rain') || condition.contains('storm')) return Colors.blueGrey;
    return Colors.grey.shade400;
  }

  // --- Construcción de Interfaces ---
  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          CircularProgressIndicator(),
          SizedBox(height: 24),
          Text(
            'Ubicando dispositivo...',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off_rounded, size: 80, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text(
              'No pudimos conectarnos',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Error desconocido',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _fetchWeather,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard() {
    final condition = _weatherData!['weather'][0]['main'].toString();
    final description = _weatherData!['weather'][0]['description'].toString();
    final temp = _weatherData!['main']['temp'].round();
    final cityName = _weatherData!['name'];
    final country = _weatherData!['sys']['country'];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primaryContainer,
                    Theme.of(context).colorScheme.surface,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    _getWeatherIcon(condition),
                    size: 100,
                    color: _getWeatherColor(condition),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '$cityName, $country',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$temp°C',
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w300,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      description.toUpperCase(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                onPressed: _saveCity,
                icon: const Icon(Icons.bookmark_add_rounded),
                label: const Text(
                  'Guardar Ubicación Actual',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clima por GPS'),
        centerTitle: true,
      ),
      body: _isLoading
          ? _buildLoading()
          : _errorMessage != null
              ? _buildError()
              : _weatherData != null
                  ? _buildWeatherCard()
                  : const Center(child: Text('Datos no disponibles')),
    );
  }
}
