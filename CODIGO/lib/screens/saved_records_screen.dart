import 'package:flutter/material.dart';
import '../services/supabase_manager.dart';
import '../models/nota_personal.dart';
import '../models/ciudad_consultada.dart';
import '../models/noticia_favorita.dart';
import '../models/equipo_favorito.dart';
import '../models/receta_guardada.dart';
import 'edit_record_screen.dart';

class SavedRecordsScreen extends StatefulWidget {
  const SavedRecordsScreen({super.key});

  @override
  State<SavedRecordsScreen> createState() => _SavedRecordsScreenState();
}

class _SavedRecordsScreenState extends State<SavedRecordsScreen> {
  final SupabaseManager _supabaseManager = SupabaseManager();
  final String userId = '00000000-0000-0000-0000-000000000123';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Registros Guardados'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Ciudades'),
              Tab(text: 'Noticias'),
              Tab(text: 'Equipos'),
              Tab(text: 'Recetas'),
              Tab(text: 'Notas'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCiudadesTab(),
            _buildNoticiasTab(), // Implementación similar
            _buildEquiposTab(), // Implementación similar
            _buildRecetasTab(), // Implementación similar
            _buildNotasTab(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EditRecordScreen()),
            );
            setState(() {}); // Refrescar listas al volver
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  // --- CIUDADES ---
  Widget _buildCiudadesTab() {
    return FutureBuilder<List<CiudadConsultada>>(
      future: _supabaseManager.obtenerCiudadesPorUsuario(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No hay ciudades guardadas.'));
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final ciudad = snapshot.data![index];
            return ListTile(
              title: Text(ciudad.nombreCiudad),
              subtitle: Text(ciudad.pais ?? ''),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  await _supabaseManager.eliminarCiudad(ciudad.id!);
                  setState(() {});
                },
              ),
            );
          },
        );
      },
    );
  }

  // --- NOTAS PERSONALES ---
  Widget _buildNotasTab() {
    return FutureBuilder<List<NotaPersonal>>(
      future: _supabaseManager.obtenerNotasPorUsuario(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No hay notas guardadas.'));
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final nota = snapshot.data![index];
            return ListTile(
              title: Text(nota.titulo),
              subtitle: Text(nota.contenido, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => EditRecordScreen(nota: nota)),
                      );
                      setState(() {});
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await _supabaseManager.eliminarNota(nota.id!);
                      setState(() {});
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- NOTICIAS ---
  Widget _buildNoticiasTab() {
    return FutureBuilder<List<NoticiaFavorita>>(
      future: _supabaseManager.obtenerNoticiasPorUsuario(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No hay noticias guardadas.'));
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final noticia = snapshot.data![index];
            return ListTile(
              title: Text(noticia.titulo),
              subtitle: Text(noticia.fuente),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  await _supabaseManager.eliminarNoticia(noticia.id!);
                  setState(() {});
                },
              ),
            );
          },
        );
      },
    );
  }

  // --- EQUIPOS ---
  Widget _buildEquiposTab() {
    return FutureBuilder<List<EquipoFavorito>>(
      future: _supabaseManager.obtenerEquiposPorUsuario(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No hay equipos guardados.'));
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final equipo = snapshot.data![index];
            return ListTile(
              title: Text(equipo.nombreEquipo),
              subtitle: Text(equipo.deporte ?? ''),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  await _supabaseManager.eliminarEquipo(equipo.id!);
                  setState(() {});
                },
              ),
            );
          },
        );
      },
    );
  }

  // --- RECETAS ---
  Widget _buildRecetasTab() {
    return FutureBuilder<List<RecetaGuardada>>(
      future: _supabaseManager.obtenerRecetasPorUsuario(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No hay recetas guardadas.'));
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final receta = snapshot.data![index];
            return ListTile(
              title: Text(receta.nombreReceta),
              subtitle: Text(receta.ingredientes ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  await _supabaseManager.eliminarReceta(receta.id!);
                  setState(() {});
                },
              ),
            );
          },
        );
      },
    );
  }
}
