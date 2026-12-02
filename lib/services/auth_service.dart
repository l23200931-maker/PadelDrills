import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Iniciar sesion
  Future<AuthResponse> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: correo,
      password: contrasena,
    );
  }

  // Registrar usuario
  Future<AuthResponse> registrarUsuario({
    required String nombre,
    required String apellidos,
    required String correo,
    required String contrasena,
    int nivelId = 1,
  }) async {
    return await _supabase.auth.signUp(
      email: correo,
      password: contrasena,
      data: {
        'nombre': nombre,
        'apellidos': apellidos,
        'nivel_id': nivelId,
      },
    );
  }

  // Cerrar sesion
  Future<void> cerrarSesion() async {
    await _supabase.auth.signOut();
  }

  // Obtener usuario actual
  User? obtenerUsuarioActual() {
    return _supabase.auth.currentUser;
  }

  // Comprobar sesion activa
  bool tieneSesionActiva() {
    return _supabase.auth.currentSession != null;
  }
}