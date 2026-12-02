import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/entrenamiento.dart';

class EntrenamientoService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Consultar los entrenamientos del usuario actual
  Future<List<Entrenamiento>> obtenerEntrenamientos() async {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw Exception('No hay una sesion activa');
    }

    final datos = await _supabase
        .from('entrenamientos')
        .select()
        .eq('usuario_id', usuario.id)
        .order('fecha_inicio', ascending: false);

    return datos
        .map((json) => Entrenamiento.fromJson(json))
        .toList();
  }

  // Registrar un entrenamiento
  Future<int> crearEntrenamiento(
    Entrenamiento entrenamiento,
  ) async {
    final datos = await _supabase
        .from('entrenamientos')
        .insert(entrenamiento.toJson())
        .select('id')
        .single();

    return datos['id'] as int;
  }

  // Actualizar un entrenamiento
  Future<void> actualizarEntrenamiento(
    Entrenamiento entrenamiento,
  ) async {
    if (entrenamiento.id == null) {
      throw ArgumentError('El entrenamiento no tiene ID');
    }

    await _supabase
        .from('entrenamientos')
        .update(entrenamiento.toJson())
        .eq('id', entrenamiento.id!);
  }

  // Finalizar un entrenamiento
  Future<void> finalizarEntrenamiento(
    int id,
    int duracionMinutos,
  ) async {
    await _supabase
        .from('entrenamientos')
        .update({
          'fecha_fin': DateTime.now().toUtc().toIso8601String(),
          'duracion_minutos': duracionMinutos,
          'estado': 'Completado',
        })
        .eq('id', id);
  }

  // Registrar un ejercicio realizado
  Future<void> registrarEjercicio({
    required int entrenamientoId,
    required int ejercicioId,
    required int duracionMinutos,
    int series = 0,
    int repeticiones = 0,
  }) async {
    await _supabase
        .from('entrenamiento_ejercicios')
        .insert({
          'entrenamiento_id': entrenamientoId,
          'ejercicio_id': ejercicioId,
          'duracion_minutos': duracionMinutos,
          'series_realizadas': series,
          'repeticiones_realizadas': repeticiones,
          'completado': true,
        });
  }

  // Consultar los ejercicios realizados
  Future<List<Map<String, dynamic>>> obtenerEjerciciosRealizados(
    int entrenamientoId,
  ) async {
    final datos = await _supabase
        .from('entrenamiento_ejercicios')
        .select('*, ejercicios(*)')
        .eq('entrenamiento_id', entrenamientoId);

    return List<Map<String, dynamic>>.from(datos);
  }

  // Calcular las estadisticas del jugador
  Future<Map<String, int>> obtenerEstadisticas() async {
    final entrenamientos = await obtenerEntrenamientos();

    final completados = entrenamientos
        .where((e) => e.estado == 'Completado')
        .toList();

    final minutosTotales = completados.fold<int>(
      0,
      (total, e) => total + (e.duracionMinutos ?? 0),
    );

    final ahora = DateTime.now();

    final inicioSemana = DateTime(
      ahora.year,
      ahora.month,
      ahora.day - (ahora.weekday - 1),
    );

    final entrenamientosSemana = completados.where((e) {
      return !e.fechaInicio.toLocal().isBefore(inicioSemana);
    }).length;

    return {
      'entrenamientos': completados.length,
      'minutos_totales': minutosTotales,
      'entrenamientos_semana': entrenamientosSemana,
    };
  }
}