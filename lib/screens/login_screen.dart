import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();

  final AuthService _authService = AuthService();

  bool _cargando = false;
  bool _ocultarContrasena = true;

  final Color oscuro = const Color(0xFF020D12);
  final Color verde = const Color(0xFF91E650);

  // INICIAR SESIÓN
  Future<void> iniciarSesion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _cargando = true;
    });

    try {
      await _authService.iniciarSesion(
        correo: _correoController.text.trim(),
        contrasena: _contrasenaController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesión iniciada correctamente'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Correo o contraseña incorrectos'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  // ABRIR PANTALLA DE REGISTRO
  void abrirRegistro() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RegisterScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: oscuro,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(30),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 450,
              ),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,

                  children: [
                    // LOGO
                    Image.asset(
                      'assets/images/logo.png',
                      height: 180,
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'Bienvenido de nuevo',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Inicia sesión y continúa mejorando tu juego',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // CAMPO DE CORREO
                    TextFormField(
                      controller: _correoController,
                      keyboardType: TextInputType.emailAddress,

                      style: const TextStyle(
                        color: Colors.white,
                      ),

                      decoration: InputDecoration(
                        labelText: 'Correo electrónico',

                        labelStyle: const TextStyle(
                          color: Colors.white70,
                        ),

                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: verde,
                        ),

                        filled: true,
                        fillColor: Colors.white10,

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(15),
                        ),
                      ),

                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Ingresa tu correo';
                        }

                        if (!RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(value.trim())) {
                          return 'Ingresa un correo válido';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // CAMPO DE CONTRASEÑA
                    TextFormField(
                      controller: _contrasenaController,
                      obscureText: _ocultarContrasena,

                      style: const TextStyle(
                        color: Colors.white,
                      ),

                      decoration: InputDecoration(
                        labelText: 'Contraseña',

                        labelStyle: const TextStyle(
                          color: Colors.white70,
                        ),

                        prefixIcon: Icon(
                          Icons.lock_outline,
                          color: verde,
                        ),

                        suffixIcon: IconButton(
                          icon: Icon(
                            _ocultarContrasena
                                ? Icons.visibility_off
                                : Icons.visibility,

                            color: Colors.white60,
                          ),

                          onPressed: () {
                            setState(() {
                              _ocultarContrasena =
                                  !_ocultarContrasena;
                            });
                          },
                        ),

                        filled: true,
                        fillColor: Colors.white10,

                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(15),
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Ingresa tu contraseña';
                        }

                        if (value.length < 6) {
                          return 'Mínimo 6 caracteres';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 30),

                    // BOTÓN INICIAR SESIÓN
                    SizedBox(
                      height: 55,

                      child: ElevatedButton(
                        onPressed:
                            _cargando ? null : iniciarSesion,

                        style: ElevatedButton.styleFrom(
                          backgroundColor: verde,
                          foregroundColor: Colors.black,

                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(15),
                          ),
                        ),

                        child: _cargando
                            ? const SizedBox(
                                height: 25,
                                width: 25,

                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Iniciar sesión',

                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // BOTÓN DE REGISTRO
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [
                        const Text(
                          '¿No tienes una cuenta?',

                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),

                        TextButton(
                          onPressed:
                              _cargando ? null : abrirRegistro,

                          child: Text(
                            'Regístrate',

                            style: TextStyle(
                              color: verde,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    const Text(
                      'ENTRENA. PRACTICA. MEJORA.',
                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}