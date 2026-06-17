import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/nota_personal.dart';
import '../models/noticia_favorita.dart';
import '../models/ciudad_consultada.dart';
import '../models/equipo_favorito.dart';
import '../models/receta_guardada.dart';

class SupabaseManager {
  final SupabaseClient _client = Supabase.instance.client;

  // ==========================================
  // CRUD PARA NOTAS PERSONALES
  // ==========================================

  Future<void> insertarNota(NotaPersonal nota) async {
    try {
      await _client.from('notas_personales').insert(nota.toJson());
    } catch (e) {
      throw Exception('Error al insertar nota: $e');
    }
  }

  Future<List<NotaPersonal>> obtenerNotasPorUsuario(String usuarioId) async {
    try {
      final List<dynamic> response = await _client
          .from('notas_personales')
          .select()
          .eq('usuario_id', usuarioId)
          .order('created_at', ascending: false);
          
      return response.map((json) => NotaPersonal.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al obtener notas: $e');
    }
  }

  Future<void> actualizarNota(String id, Map<String, dynamic> datosActualizados) async {
    try {
      datosActualizados['actualizado_at'] = DateTime.now().toIso8601String();
      await _client
          .from('notas_personales')
          .update(datosActualizados)
          .eq('id', id);
    } catch (e) {
      throw Exception('Error al actualizar nota: $e');
    }
  }

  Future<void> eliminarNota(String id) async {
    try {
      await _client.from('notas_personales').delete().eq('id', id);
    } catch (e) {
      throw Exception('Error al eliminar nota: $e');
    }
  }

  // ==========================================
  // CRUD PARA CIUDADES CONSULTADAS
  // ==========================================
  Future<void> insertarCiudad(CiudadConsultada ciudad) async {
    await _client.from('ciudades_consultadas').insert(ciudad.toJson());
  }

  Future<List<CiudadConsultada>> obtenerCiudadesPorUsuario(String usuarioId) async {
    final response = await _client.from('ciudades_consultadas').select().eq('usuario_id', usuarioId).order('created_at', ascending: false);
    return response.map((json) => CiudadConsultada.fromJson(json)).toList();
  }

  Future<void> eliminarCiudad(String id) async {
    await _client.from('ciudades_consultadas').delete().eq('id', id);
  }

  // ==========================================
  // CRUD PARA NOTICIAS FAVORITAS
  // ==========================================
  Future<void> insertarNoticia(NoticiaFavorita noticia) async {
    await _client.from('noticias_favoritas').insert(noticia.toJson());
  }

  Future<List<NoticiaFavorita>> obtenerNoticiasPorUsuario(String usuarioId) async {
    final response = await _client.from('noticias_favoritas').select().eq('usuario_id', usuarioId).order('created_at', ascending: false);
    return response.map((json) => NoticiaFavorita.fromJson(json)).toList();
  }

  Future<void> eliminarNoticia(String id) async {
    await _client.from('noticias_favoritas').delete().eq('id', id);
  }

  // ==========================================
  // CRUD PARA EQUIPOS FAVORITOS
  // ==========================================
  Future<void> insertarEquipo(EquipoFavorito equipo) async {
    await _client.from('equipos_favoritos').insert(equipo.toJson());
  }

  Future<List<EquipoFavorito>> obtenerEquiposPorUsuario(String usuarioId) async {
    final response = await _client.from('equipos_favoritos').select().eq('usuario_id', usuarioId).order('created_at', ascending: false);
    return response.map((json) => EquipoFavorito.fromJson(json)).toList();
  }

  Future<void> eliminarEquipo(String id) async {
    await _client.from('equipos_favoritos').delete().eq('id', id);
  }

  // ==========================================
  // CRUD PARA RECETAS GUARDADAS
  // ==========================================
  Future<void> insertarReceta(RecetaGuardada receta) async {
    await _client.from('recetas_guardadas').insert(receta.toJson());
  }

  Future<List<RecetaGuardada>> obtenerRecetasPorUsuario(String usuarioId) async {
    final response = await _client.from('recetas_guardadas').select().eq('usuario_id', usuarioId).order('created_at', ascending: false);
    return response.map((json) => RecetaGuardada.fromJson(json)).toList();
  }

  Future<void> eliminarReceta(String id) async {
    await _client.from('recetas_guardadas').delete().eq('id', id);
  }
}
