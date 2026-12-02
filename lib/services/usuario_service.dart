import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/usuario.dart';
import '../models/nivel.dart';

class UsuarioService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Obtener el perfil del usuario actual
  Future<Usuario> obtenerUsuarioActual() async {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw Exception('No hay una sesion activa');
    }

    final datos = await _supabase
        .from('usuarios')
        .select()
        .eq('id', usuario.id)
        .single();

    return Usuario.fromJson(datos);
  }

  // Actualizar los datos del perfil
  Future<void> actualizarUsuario(Usuario usuario) async {
    final usuarioActual = _supabase.auth.currentUser;

    if (usuarioActual == null) {
      throw Exception('No hay una sesion activa');
    }

    if (usuario.id != usuarioActual.id) {
      throw Exception('No puedes modificar otro perfil');
    }

    await _supabase
        .from('usuarios')
        .update(usuario.toJson())
        .eq('id', usuarioActual.id);
  }

  // Obtener el correo del usuario
  String obtenerCorreo() {
    return _supabase.auth.currentUser?.email ?? '';
  }

  // Consultar el nivel del jugador
  Future<Nivel> obtenerNivel(int nivelId) async {
    final datos = await _supabase
        .from('niveles')
        .select()
        .eq('id', nivelId)
        .single();

    return Nivel.fromJson(datos);
  }

  // Consultar todos los niveles disponibles
  Future<List<Nivel>> obtenerNiveles() async {
    final datos = await _supabase
        .from('niveles')
        .select()
        .order('id');

    return datos
        .map((json) => Nivel.fromJson(json))
        .toList();
  }
}