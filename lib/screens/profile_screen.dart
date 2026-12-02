import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/bottom_nav_bar.dart';

import '../models/usuario.dart';
import '../models/nivel.dart';

import '../services/usuario_service.dart';
import '../services/auth_service.dart';
import '../services/entrenamiento_service.dart';

import 'home_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color verde = Color(0xFF8BE83F);
  static const Color oscuro = Color(0xFF001116);
  static const Color tarjeta = Color(0xFFF0F4F8);

  final UsuarioService _usuarioService = UsuarioService();
  final AuthService _authService = AuthService();
  final EntrenamientoService _entrenamientoService = EntrenamientoService();

  Usuario? usuario;

  List<Nivel> niveles = [];

  String correo = '';
  String nombreNivel = '';

  int totalEntrenamientos = 0;
  int minutosTotales = 0;

  bool cargando = true;
  bool cerrandoSesion = false;

  String? error;

  @override
  void initState() {
    super.initState();
    cargarPerfil();
  }

  // ==========================================
  // CARGAR PERFIL DESDE SUPABASE
  // ==========================================

  Future<void> cargarPerfil() async {
    if (!mounted) return;

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final sesion = Supabase.instance.client.auth.currentUser;

      if (sesion == null) {
        throw Exception('No hay una sesión activa');
      }

      final datosUsuario = await _usuarioService.obtenerUsuarioActual();

      final listaNiveles = await _usuarioService.obtenerNiveles();

      final entrenamientos = await _entrenamientoService
          .obtenerEntrenamientos();

      final completados = entrenamientos
          .where(
            (entrenamiento) =>
                entrenamiento.estado.toLowerCase().trim() == 'completado',
          )
          .toList();

      int minutos = 0;

      for (final entrenamiento in completados) {
        minutos += entrenamiento.duracionMinutos ?? 0;
      }

      String nivelEncontrado = 'Sin nivel';

      for (final nivel in listaNiveles) {
        if (nivel.id == datosUsuario.nivelId) {
          nivelEncontrado = nivel.nombre;
          break;
        }
      }

      if (!mounted) return;

      setState(() {
        usuario = datosUsuario;
        niveles = listaNiveles;
        correo = sesion.email ?? 'Sin correo';
        nombreNivel = nivelEncontrado;

        totalEntrenamientos = completados.length;
        minutosTotales = minutos;

        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No se pudo cargar tu perfil';
      });

      debugPrint('Error al cargar perfil: $e');
    }
  }

  // ==========================================
  // FORMATEAR TIEMPO
  // ==========================================

  String formatearTiempo(int minutos) {
    if (minutos < 60) {
      return '$minutos min';
    }

    final horas = minutos ~/ 60;
    final restantes = minutos % 60;

    if (restantes == 0) {
      return '$horas h';
    }

    return '$horas h $restantes m';
  }

  // ==========================================
  // FORMATEAR FECHA
  // ==========================================

  String formatearFecha(DateTime? fecha) {
    if (fecha == null) {
      return 'No disponible';
    }

    final local = fecha.toLocal();

    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');

    return '$dia/$mes/${local.year}';
  }

  // ==========================================
  // EDITAR PERFIL
  // ==========================================

  Future<void> editarPerfil() async {
    final actual = usuario;

    if (actual == null) return;

    final actualizado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          usuario: actual,
          correo: correo,
          niveles: niveles,
        ),
      ),
    );

    if (!mounted) return;

    if (actualizado == true) {
      await cargarPerfil();

      if (!mounted) return;

      if (error == null) {
        mostrarMensaje('Perfil actualizado correctamente', Colors.green);
      }
    }
  }

  // ==========================================
  // MOSTRAR MENSAJES
  // ==========================================

  void mostrarMensaje(String mensaje, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje), backgroundColor: color));
  }

  // ==========================================
  // CERRAR SESION
  // ==========================================

  Future<void> cerrarSesion() async {
    if (cerrandoSesion) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Text('Cerrar sesión'),

          content: const Text('¿Estás seguro de que deseas cerrar sesión?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Cerrar sesión'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    setState(() {
      cerrandoSesion = true;
    });

    try {
      await _authService.cerrarSesion();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cerrandoSesion = false;
      });

      mostrarMensaje(
        'No se pudo cerrar sesión. Intenta nuevamente.',
        Colors.red,
      );

      debugPrint('Error al cerrar sesión: $e');
    }
  }

  // ==========================================
  // REGRESAR A INICIO
  // ==========================================

  void regresarInicio() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  // ==========================================
  // MOSTRAR ERROR
  // ==========================================

  Widget mostrarError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            const Icon(Icons.error_outline, color: Colors.grey, size: 65),

            const SizedBox(height: 15),

            Text(error ?? 'Ocurrió un error', textAlign: TextAlign.center),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: verde,
                foregroundColor: Colors.black,
              ),

              onPressed: cargarPerfil,

              child: const Text('Reintentar'),
            ),

            const SizedBox(height: 10),

            TextButton(
              onPressed: cerrandoSesion ? null : cerrarSesion,
              child: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // PANTALLA PRINCIPAL
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      bottomNavigationBar: cerrandoSesion
          ? null
          : const PadelBottomNavBar(currentIndex: 4),

      appBar: AppBar(
        backgroundColor: oscuro,
        foregroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading: false,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),

          onPressed: cerrandoSesion ? null : regresarInicio,
        ),

        title: const Text('Mi perfil'),

        actions: [
          IconButton(
            tooltip: 'Actualizar perfil',

            onPressed: cargando || cerrandoSesion ? null : cargarPerfil,

            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),

      body: cerrandoSesion
          ? const Center(child: CircularProgressIndicator(color: verde))
          : cargando
          ? const Center(child: CircularProgressIndicator(color: verde))
          : error != null || usuario == null
          ? mostrarError()
          : mostrarPerfil(),
    );
  }

  // ==========================================
  // CONTENIDO DEL PERFIL
  // ==========================================

  Widget mostrarPerfil() {
    final actual = usuario!;

    return RefreshIndicator(
      color: verde,
      onRefresh: cargarPerfil,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),

        children: [
          // INFORMACION DEL JUGADOR

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),

            decoration: BoxDecoration(
              color: oscuro,
              borderRadius: BorderRadius.circular(22),
            ),

            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,

                  decoration: const BoxDecoration(
                    color: verde,
                    shape: BoxShape.circle,
                  ),

                  child: const Icon(Icons.person, size: 55, color: oscuro),
                ),

                const SizedBox(height: 15),

                Text(
                  '${actual.nombre} ${actual.apellidos}'.trim(),
                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Jugador de pádel',

                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),

                const SizedBox(height: 10),

                Text(
                  correo,
                  textAlign: TextAlign.center,

                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),

                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),

                  decoration: BoxDecoration(
                    color: verde,
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    'Nivel $nombreNivel',

                    style: const TextStyle(
                      color: oscuro,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  'Miembro desde ${formatearFecha(actual.fechaRegistro)}',

                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // ESTADISTICAS REALES
          const Text(
            'Mis estadísticas',

            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: oscuro,
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _estadistica(
                  Icons.emoji_events,
                  '$totalEntrenamientos',
                  'Entrenamientos',
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _estadistica(
                  Icons.timer,
                  formatearTiempo(minutosTotales),
                  'Tiempo total',
                ),
              ),
            ],
          ),

          const SizedBox(height: 30),

          // OPCIONES DE CUENTA
          const Text(
            'Mi cuenta',

            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: oscuro,
            ),
          ),

          const SizedBox(height: 15),

          _opcion(
            Icons.edit,
            'Editar perfil',
            'Personaliza tu información',
            editarPerfil,
          ),

          _opcion(
            Icons.notifications_outlined,
            'Notificaciones',
            'Configura tus avisos',
            null,
          ),

          _opcion(
            Icons.settings_outlined,
            'Configuración',
            'Preferencias de la aplicación',
            null,
          ),

          _opcion(
            Icons.info_outline,
            'Acerca de PadelDrills',
            'Información de la aplicación',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutPadelDrillsScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 25),

          // CERRAR SESION
          SizedBox(
            width: double.infinity,

            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.all(16),

                side: const BorderSide(color: Colors.red),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),

              onPressed: cerrandoSesion ? null : cerrarSesion,

              icon: const Icon(Icons.logout),

              label: const Text(
                'Cerrar sesión',

                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==========================================
  // TARJETAS DE ESTADISTICAS
  // ==========================================

  Widget _estadistica(IconData icono, String valor, String titulo) {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          Icon(icono, color: verde, size: 35),

          const SizedBox(height: 10),

          FittedBox(
            fit: BoxFit.scaleDown,

            child: Text(
              valor,

              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: oscuro,
              ),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            titulo,
            textAlign: TextAlign.center,

            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // OPCIONES DEL PERFIL
  // ==========================================

  Widget _opcion(
    IconData icono,
    String titulo,
    String subtitulo,
    VoidCallback? accion,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),

      decoration: BoxDecoration(
        color: tarjeta,
        borderRadius: BorderRadius.circular(15),
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),

        leading: Icon(icono, color: oscuro, size: 28),

        title: Text(
          titulo,

          style: const TextStyle(fontWeight: FontWeight.bold, color: oscuro),
        ),

        subtitle: Text(subtitulo),

        trailing: const Icon(Icons.arrow_forward_ios, size: 16),

        onTap: accion,
      ),
    );
  }
}

// ==========================================
// PANTALLA EDITAR PERFIL
// ==========================================

class EditProfileScreen extends StatefulWidget {
  final Usuario usuario;
  final String correo;
  final List<Nivel> niveles;

  const EditProfileScreen({
    super.key,
    required this.usuario,
    required this.correo,
    required this.niveles,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const Color verde = Color(0xFF8BE83F);
  static const Color oscuro = Color(0xFF001116);
  static const Color tarjeta = Color(0xFFF0F4F8);

  final UsuarioService _usuarioService = UsuarioService();

  final _formKey = GlobalKey<FormState>();

  late TextEditingController nombreController;
  late TextEditingController apellidosController;

  int? nivelSeleccionado;

  bool guardando = false;

  @override
  void initState() {
    super.initState();

    nombreController = TextEditingController(text: widget.usuario.nombre);

    apellidosController = TextEditingController(text: widget.usuario.apellidos);

    if (widget.niveles.any((nivel) => nivel.id == widget.usuario.nivelId)) {
      nivelSeleccionado = widget.usuario.nivelId;
    }
  }

  @override
  void dispose() {
    nombreController.dispose();
    apellidosController.dispose();

    super.dispose();
  }

  // ==========================================
  // GUARDAR CAMBIOS
  // ==========================================

  Future<void> guardarCambios() async {
    if (guardando) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (nivelSeleccionado == null) {
      return;
    }

    setState(() {
      guardando = true;
    });

    try {
      final usuarioActualizado = Usuario(
        id: widget.usuario.id,
        nombre: nombreController.text.trim(),
        apellidos: apellidosController.text.trim(),
        nivelId: nivelSeleccionado!,
        fotoUrl: widget.usuario.fotoUrl,
        fechaRegistro: widget.usuario.fechaRegistro,
      );

      await _usuarioService.actualizarUsuario(usuarioActualizado);

      // COMPROBAR QUE LOS CAMBIOS SE GUARDARON

      final verificado = await _usuarioService.obtenerUsuarioActual();

      if (verificado.nombre != usuarioActualizado.nombre ||
          verificado.apellidos != usuarioActualizado.apellidos ||
          verificado.nivelId != usuarioActualizado.nivelId) {
        throw Exception('No se pudieron verificar los cambios');
      }

      if (!mounted) return;

      setState(() {
        guardando = false;
      });

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        guardando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,

          content: Text('No se pudieron guardar o verificar los cambios.'),
        ),
      );

      debugPrint('Error al actualizar usuario: $e');
    }
  }

  // ==========================================
  // DISEÑO DE LOS CAMPOS
  // ==========================================

  InputDecoration decoracion(String texto, IconData icono) {
    return InputDecoration(
      labelText: texto,

      prefixIcon: Icon(icono, color: oscuro),

      filled: true,
      fillColor: tarjeta,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),

        borderSide: const BorderSide(color: verde, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !guardando,

      child: Scaffold(
        backgroundColor: Colors.white,

        appBar: AppBar(
          backgroundColor: oscuro,
          foregroundColor: Colors.white,
          title: const Text('Editar perfil'),
          centerTitle: true,

          leading: IconButton(
            onPressed: guardando
                ? null
                : () {
                    Navigator.pop(context);
                  },

            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),

        body: SafeArea(
          child: Form(
            key: _formKey,

            child: ListView(
              padding: const EdgeInsets.all(25),

              children: [
                Center(
                  child: Container(
                    width: 105,
                    height: 105,

                    decoration: const BoxDecoration(
                      color: verde,
                      shape: BoxShape.circle,
                    ),

                    child: const Icon(Icons.person, size: 65, color: oscuro),
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Información personal',

                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: oscuro,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Actualiza tus datos y tu nivel de juego.',

                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),

                const SizedBox(height: 30),

                // NOMBRE
                TextFormField(
                  controller: nombreController,
                  enabled: !guardando,

                  textCapitalization: TextCapitalization.words,

                  decoration: decoracion('Nombre', Icons.person_outline),

                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Ingresa tu nombre';
                    }

                    if (valor.trim().length < 2) {
                      return 'Ingresa un nombre válido';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // APELLIDOS
                TextFormField(
                  controller: apellidosController,
                  enabled: !guardando,

                  textCapitalization: TextCapitalization.words,

                  decoration: decoracion('Apellidos', Icons.badge_outlined),

                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Ingresa tus apellidos';
                    }

                    if (valor.trim().length < 2) {
                      return 'Ingresa apellidos válidos';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // CORREO NO EDITABLE
                InputDecorator(
                  decoration: decoracion(
                    'Correo electrónico',
                    Icons.email_outlined,
                  ),

                  child: Text(
                    widget.correo,

                    style: const TextStyle(color: Colors.grey, fontSize: 15),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'El correo está asociado a tu cuenta de acceso.',

                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),

                const SizedBox(height: 22),

                // NIVEL DINAMICO
                DropdownButtonFormField<int>(
                  initialValue: nivelSeleccionado,
                  isExpanded: true,

                  decoration: decoracion('Nivel de juego', Icons.bar_chart),

                  items: widget.niveles.map((nivel) {
                    return DropdownMenuItem<int>(
                      value: nivel.id,

                      child: Text(nivel.nombre),
                    );
                  }).toList(),

                  onChanged: guardando
                      ? null
                      : (valor) {
                          setState(() {
                            nivelSeleccionado = valor;
                          });
                        },

                  validator: (valor) {
                    if (valor == null) {
                      return 'Selecciona tu nivel';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 35),

                // GUARDAR CAMBIOS
                SizedBox(
                  width: double.infinity,
                  height: 58,

                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: verde,
                      foregroundColor: Colors.black,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),

                    onPressed: guardando ? null : guardarCambios,

                    icon: guardando
                        ? const SizedBox(
                            width: 22,
                            height: 22,

                            child: CircularProgressIndicator(
                              color: oscuro,
                              strokeWidth: 3,
                            ),
                          )
                        : const Icon(Icons.save_outlined),

                    label: Text(
                      guardando ? 'Guardando cambios...' : 'Guardar cambios',

                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: oscuro,

                      side: const BorderSide(color: oscuro),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),

                    onPressed: guardando
                        ? null
                        : () {
                            Navigator.pop(context);
                          },

                    child: const Text('Cancelar'),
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

// ==========================================
// PANTALLA ACERCA DE PADELDRILLS
// ==========================================

class AboutPadelDrillsScreen extends StatelessWidget {
  const AboutPadelDrillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Acerca de'),
        backgroundColor: const Color(0xFF001116),
        foregroundColor: Colors.white,
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(25),

          children: [
            const SizedBox(height: 40),

            const Icon(
              Icons.sports_tennis,
              size: 100,
              color: Color(0xFF8BE83F),
            ),

            const SizedBox(height: 25),

            const Text(
              'PadelDrills',
              textAlign: TextAlign.center,

              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            const Text(
              'ENTRENA. PRACTICA. MEJORA.',
              textAlign: TextAlign.center,

              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'PadelDrills es una aplicación diseñada '
              'para ayudar a los jugadores de pádel '
              'a mejorar sus habilidades mediante '
              'ejercicios y rutinas de entrenamiento.',

              textAlign: TextAlign.center,

              style: TextStyle(fontSize: 16, height: 1.6),
            ),

            const SizedBox(height: 30),

            const Text(
              'Versión 1.0',
              textAlign: TextAlign.center,

              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 50),

            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8BE83F),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.all(16),
                ),

                onPressed: () {
                  Navigator.pop(context);
                },

                child: const Text(
                  'Regresar a mi perfil',

                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
