import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Supabase. Reemplaza con tus credenciales reales.
  await Supabase.initialize(
    url: 'https://ayomrqlnqfxprwsvlzci.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImF5b21ycWxucWZ4cHJ3c3ZsemNpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEzMTAxODUsImV4cCI6MjA5Njg4NjE4NX0.nIeEf3VHPRxOYcFR0dOInQfooa9CQqDDqZt_Vgoc2Js',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi App Modular',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}

