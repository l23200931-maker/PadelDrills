import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/ejercicio.dart';
import '../models/categoria.dart';
import '../models/nivel.dart';

class EjercicioService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Consultar todos los ejercicios
  Future<List<Ejercicio>> obtenerEjercicios() async {
    final datos = await _supabase
        .from('ejercicios')
        .select()
        .order('id');

    return datos
        .map((json) => Ejercicio.fromJson(json))
        .toList();
  }

  // Consultar un ejercicio por su ID
  Future<Ejercicio> obtenerEjercicioPorId(int id) async {
    final datos = await _supabase
        .from('ejercicios')
        .select()
        .eq('id', id)
        .single();

    return Ejercicio.fromJson(datos);
  }

  // Registrar un nuevo ejercicio
  Future<void> crearEjercicio(Ejercicio ejercicio) async {
    await _supabase
        .from('ejercicios')
        .insert(ejercicio.toJson());
  }

 // Actualizar un ejercicio existente
Future<void> actualizarEjercicio(Ejercicio ejercicio) async {
  if (ejercicio.id == null) {
    throw ArgumentError('El ejercicio no tiene ID');
  }

  final datos = await _supabase
      .from('ejercicios')
      .update(ejercicio.toJson())
      .eq('id', ejercicio.id!)
      .select('id');

  if (datos.isEmpty) {
    throw Exception('No se pudo actualizar el ejercicio');
  }
}

// Eliminar un ejercicio
Future<void> eliminarEjercicio(int id) async {
  final datos = await _supabase
      .from('ejercicios')
      .delete()
      .eq('id', id)
      .select('id');

  if (datos.isEmpty) {
    throw Exception('No se pudo eliminar el ejercicio');
  }
}
  // Obtener las categorias disponibles
  Future<List<Categoria>> obtenerCategorias() async {
    final datos = await _supabase
        .from('categorias')
        .select()
        .order('id');

    return datos
        .map((json) => Categoria.fromJson(json))
        .toList();
  }

  // Obtener los niveles disponibles
  Future<List<Nivel>> obtenerNiveles() async {
    final datos = await _supabase
        .from('niveles')
        .select()
        .order('id');

    return datos
        .map((json) => Nivel.fromJson(json))
        .toList();
  }

  // Consultar ejercicios por categoria
  Future<List<Ejercicio>> obtenerPorCategoria(int categoriaId) async {
    final datos = await _supabase
        .from('ejercicios')
        .select()
        .eq('categoria_id', categoriaId)
        .order('id');

    return datos
        .map((json) => Ejercicio.fromJson(json))
        .toList();
  }

  // Consultar ejercicios por nivel
  Future<List<Ejercicio>> obtenerPorNivel(int nivelId) async {
    final datos = await _supabase
        .from('ejercicios')
        .select()
        .eq('nivel_id', nivelId)
        .order('id');

    return datos
        .map((json) => Ejercicio.fromJson(json))
        .toList();
  }
}