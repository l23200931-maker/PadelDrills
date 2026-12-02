import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/rutina.dart';

class RutinaService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Consultar todas las rutinas
  Future<List<Rutina>> obtenerRutinas() async {
    final datos = await _supabase
        .from('rutinas')
        .select()
        .order('id');

    return datos
        .map((json) => Rutina.fromJson(json))
        .toList();
  }

  // Consultar una rutina por su ID
  Future<Rutina> obtenerRutinaPorId(int id) async {
    final datos = await _supabase
        .from('rutinas')
        .select()
        .eq('id', id)
        .single();

    return Rutina.fromJson(datos);
  }

  // Consultar las rutinas por nivel
  Future<List<Rutina>> obtenerPorNivel(int nivelId) async {
    final datos = await _supabase
        .from('rutinas')
        .select()
        .eq('nivel_id', nivelId)
        .order('id');

    return datos
        .map((json) => Rutina.fromJson(json))
        .toList();
  }

  // Obtener los ejercicios que pertenecen a una rutina
  Future<List<Map<String, dynamic>>> obtenerEjerciciosRutina(
    int rutinaId,
  ) async {
    final datos = await _supabase
        .from('rutina_ejercicios')
        .select('''
          id,
          orden,
          series,
          repeticiones,
          ejercicios (*)
        ''')
        .eq('rutina_id', rutinaId)
        .order('orden');

    return List<Map<String, dynamic>>.from(datos);
  }
}