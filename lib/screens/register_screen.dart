import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  final _nombreController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _confirmarController = TextEditingController();

  static const oscuro = Color(0xFF020D12);
  static const verde = Color(0xFF91E650);

  bool _cargando = false;
  bool _cargandoNiveles = true;
  bool _ocultarContrasena = true;
  bool _ocultarConfirmacion = true;

  int? _nivelSeleccionado;

  List<Map<String, dynamic>> _niveles = [];

  @override
  void initState() {
    super.initState();
    cargarNiveles();
  }

  // Consultar niveles desde Supabase
  Future<void> cargarNiveles() async {
    try {
      final datos = await Supabase.instance.client
          .from('niveles')
          .select('id, nombre')
          .order('id');

      if (!mounted) return;

      setState(() {
        _niveles = List<Map<String, dynamic>>.from(datos);
        _cargandoNiveles = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargandoNiveles = false;
      });

      mostrarMensaje('No se pudieron cargar los niveles');
    }
  }

  // Mostrar mensajes
  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  // Registrar usuario
  Future<void> registrar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_nivelSeleccionado == null) {
      mostrarMensaje('Selecciona tu nivel de juego');
      return;
    }

    setState(() {
      _cargando = true;
    });

    try {
      final respuesta = await _authService.registrarUsuario(
        nombre: _nombreController.text.trim(),
        apellidos: _apellidosController.text.trim(),
        correo: _correoController.text.trim(),
        contrasena: _contrasenaController.text,
        nivelId: _nivelSeleccionado!,
      );

      if (!mounted) return;

      if (respuesta.user != null) {
        mostrarMensaje(
          respuesta.session == null
              ? 'Revisa tu correo para confirmar tu cuenta'
              : 'Cuenta registrada correctamente',
        );

        if (respuesta.session != null) {
          await _authService.cerrarSesion();
        }

        if (!mounted) return;

        Navigator.pop(context);
      } else {
        mostrarMensaje('No se pudo completar el registro');
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      mostrarMensaje(e.message);
    } catch (e) {
      if (!mounted) return;
      mostrarMensaje('Ocurrió un error al registrar la cuenta');
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  // Diseño de los campos
  InputDecoration decoracion(
    String texto,
    IconData icono, {
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: texto,
      labelStyle: const TextStyle(color: Colors.white70),
      prefixIcon: Icon(icono, color: verde),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFF10232B),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: verde),
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidosController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: oscuro,

      appBar: AppBar(
        backgroundColor: oscuro,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 10,
          ),

          child: Form(
            key: _formKey,

            child: Column(
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 130,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 20),

                const Text(
                  'Crea tu cuenta',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Comienza a mejorar tu juego con PadelDrills',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 30),

                // Nombre
                TextFormField(
                  controller: _nombreController,
                  style: const TextStyle(color: Colors.white),
                  decoration: decoracion(
                    'Nombre',
                    Icons.person_outline,
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Ingresa tu nombre';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Apellidos
                TextFormField(
                  controller: _apellidosController,
                  style: const TextStyle(color: Colors.white),
                  decoration: decoracion(
                    'Apellidos',
                    Icons.person_outline,
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Ingresa tus apellidos';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Correo
                TextFormField(
                  controller: _correoController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.white),
                  decoration: decoracion(
                    'Correo electrónico',
                    Icons.email_outlined,
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Ingresa tu correo';
                    }

                    if (!RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch(valor.trim())) {
                      return 'Ingresa un correo válido';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Nivel de dificultad
                if (_cargandoNiveles)
                  const CircularProgressIndicator(color: verde)
                else if (_niveles.isEmpty)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _cargandoNiveles = true;
                      });
                      cargarNiveles();
                    },
                    child: const Text(
                      'Volver a cargar niveles',
                      style: TextStyle(color: verde),
                    ),
                  )
                else
                  DropdownButtonFormField<int>(
                    initialValue: _nivelSeleccionado,
                    dropdownColor: const Color(0xFF10232B),
                    style: const TextStyle(color: Colors.white),
                    decoration: decoracion(
                      'Nivel de juego',
                      Icons.sports_tennis,
                    ),
                    items: _niveles.map((nivel) {
                      return DropdownMenuItem<int>(
                        value: nivel['id'] as int,
                        child: Text(nivel['nombre'].toString()),
                      );
                    }).toList(),
                    onChanged: (valor) {
                      setState(() {
                        _nivelSeleccionado = valor;
                      });
                    },
                    validator: (valor) {
                      if (valor == null) {
                        return 'Selecciona tu nivel';
                      }
                      return null;
                    },
                  ),

                const SizedBox(height: 15),

                // Contraseña
                TextFormField(
                  controller: _contrasenaController,
                  obscureText: _ocultarContrasena,
                  style: const TextStyle(color: Colors.white),
                  decoration: decoracion(
                    'Contraseña',
                    Icons.lock_outline,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _ocultarContrasena
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.white54,
                      ),
                      onPressed: () {
                        setState(() {
                          _ocultarContrasena =
                              !_ocultarContrasena;
                        });
                      },
                    ),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.length < 6) {
                      return 'Utiliza al menos 6 caracteres';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Confirmar contraseña
                TextFormField(
                  controller: _confirmarController,
                  obscureText: _ocultarConfirmacion,
                  style: const TextStyle(color: Colors.white),
                  decoration: decoracion(
                    'Confirmar contraseña',
                    Icons.lock_outline,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _ocultarConfirmacion
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.white54,
                      ),
                      onPressed: () {
                        setState(() {
                          _ocultarConfirmacion =
                              !_ocultarConfirmacion;
                        });
                      },
                    ),
                  ),
                  validator: (valor) {
                    if (valor != _contrasenaController.text) {
                      return 'Las contraseñas no coinciden';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 30),

                // Botón de registro
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _cargando || _cargandoNiveles
                        ? null
                        : registrar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: verde,
                      foregroundColor: oscuro,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _cargando
                        ? const CircularProgressIndicator(
                            color: oscuro,
                          )
                        : const Text(
                            'Crear cuenta',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                TextButton(
                  onPressed: _cargando
                      ? null
                      : () => Navigator.pop(context),
                  child: const Text(
                    '¿Ya tienes una cuenta? Inicia sesión',
                    style: TextStyle(color: verde),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}