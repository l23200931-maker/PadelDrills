import 'package:flutter/material.dart';

import '../widgets/bottom_nav_bar.dart';
import '../models/rutina.dart';
import '../models/ejercicio.dart';
import '../services/rutina_service.dart';
import '../services/ejercicio_service.dart';
import 'home_screen.dart';

class RoutinesScreen extends StatefulWidget {
  const RoutinesScreen({super.key});

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  static const Color verde = Color(0xFF8BE83F);
  static const Color oscuro = Color(0xFF001116);
  static const Color tarjeta = Color(0xFFF0F4F8);

  final RutinaService _rutinaService = RutinaService();
  final EjercicioService _ejercicioService = EjercicioService();

  List<Rutina> rutinas = [];
  Map<int, String> niveles = {};

  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarRutinas();
  }

  Future<void> cargarRutinas() async {
    if (!mounted) return;

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final listaRutinas = await _rutinaService.obtenerRutinas();
      final listaNiveles = await _ejercicioService.obtenerNiveles();

      if (!mounted) return;

      setState(() {
        rutinas = listaRutinas;

        niveles = {for (final nivel in listaNiveles) nivel.id: nivel.nombre};

        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No se pudieron cargar las rutinas';
      });

      debugPrint('Error al cargar rutinas: $e');
    }
  }

  String obtenerImagen(Rutina rutina) {
    final nombre = rutina.nombre.toLowerCase();

    if (nombre.contains('bandeja')) {
      return 'assets/images/bandeja.png';
    }

    if (nombre.contains('smash') || nombre.contains('remate')) {
      return 'assets/images/smash.png';
    }

    if (nombre.contains('principiante') ||
        nombre.contains('básico') ||
        nombre.contains('basico')) {
      return 'assets/images/principiante_nuevo.png';
    }

    if (nombre.contains('completo') || nombre.contains('integral')) {
      return 'assets/images/completo.png';
    }

    if (rutina.nivelId == 1) {
      return 'assets/images/principiante_nuevo.png';
    }

    return 'assets/images/completo.png';
  }

  IconData obtenerIcono(String nombre) {
    final texto = nombre.toLowerCase();

    if (texto.contains('smash') || texto.contains('remate')) {
      return Icons.flash_on;
    }

    if (texto.contains('defensa')) {
      return Icons.shield_outlined;
    }

    if (texto.contains('movimiento') || texto.contains('desplazamiento')) {
      return Icons.directions_run;
    }

    if (texto.contains('completo') || texto.contains('integral')) {
      return Icons.fitness_center;
    }

    return Icons.sports_tennis;
  }

  void regresarInicio() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  Widget mostrarError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.grey, size: 60),

            const SizedBox(height: 15),

            Text(error ?? 'Ocurrió un error', textAlign: TextAlign.center),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: verde,
                foregroundColor: Colors.black,
              ),
              onPressed: cargarRutinas,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget mostrarEstadoVacio() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 65, color: Colors.grey),

          SizedBox(height: 15),

          Text(
            'No hay rutinas disponibles',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      bottomNavigationBar: const PadelBottomNavBar(currentIndex: 2),

      appBar: AppBar(
        backgroundColor: oscuro,
        foregroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading: false,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
          onPressed: regresarInicio,
        ),

        title: const Text('Mis rutinas'),

        actions: [
          IconButton(
            tooltip: 'Actualizar rutinas',
            onPressed: cargando ? null : cargarRutinas,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),

      body: cargando
          ? const Center(child: CircularProgressIndicator(color: verde))
          : error != null
          ? mostrarError()
          : rutinas.isEmpty
          ? mostrarEstadoVacio()
          : RefreshIndicator(
              color: verde,
              onRefresh: cargarRutinas,

              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),

                padding: const EdgeInsets.all(20),

                children: [
                  const Text(
                    'Entrena a tu ritmo',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: oscuro,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Explora rutinas diseñadas para mejorar tu juego.',
                    style: TextStyle(fontSize: 15, color: Colors.grey),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    '${rutinas.length} rutinas disponibles',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  ...rutinas.map((rutina) {
                    return tarjetaRutina(rutina);
                  }),

                  const SizedBox(height: 15),
                ],
              ),
            ),
    );
  }

  Widget tarjetaRutina(Rutina rutina) {
    final nivel = niveles[rutina.nivelId] ?? 'Sin nivel';
    final duracion = '${rutina.duracionMinutos} min';

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: tarjeta,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color: oscuro,
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Icon(
                  obtenerIcono(rutina.nombre),
                  color: verde,
                  size: 35,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      rutina.nombre,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: oscuro,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      '$duracion • $nivel',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Text(
            rutina.descripcion,
            style: const TextStyle(fontSize: 14, color: oscuro),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,

            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: verde,
                foregroundColor: Colors.black,

                padding: const EdgeInsets.symmetric(vertical: 14),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              onPressed: rutina.id == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RoutineDetailScreen(
                            rutina: rutina,
                            nivel: nivel,
                            imagen: obtenerImagen(rutina),
                          ),
                        ),
                      );
                    },

              child: const Text(
                'Ver rutina',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// PANTALLA DE DETALLE DE RUTINA
// ==========================================

class RoutineDetailScreen extends StatefulWidget {
  final Rutina rutina;
  final String nivel;
  final String imagen;

  const RoutineDetailScreen({
    super.key,
    required this.rutina,
    required this.nivel,
    required this.imagen,
  });

  @override
  State<RoutineDetailScreen> createState() => _RoutineDetailScreenState();
}

class _RoutineDetailScreenState extends State<RoutineDetailScreen> {
  static const Color verde = Color(0xFF8BE83F);
  static const Color oscuro = Color(0xFF001116);
  static const Color tarjeta = Color(0xFFF0F4F8);

  final RutinaService _rutinaService = RutinaService();

  List<Map<String, dynamic>> ejercicios = [];

  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarEjercicios();
  }

  Future<void> cargarEjercicios() async {
    if (!mounted) return;

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final id = widget.rutina.id;

      if (id == null) {
        throw Exception('La rutina no tiene ID');
      }

      final datos = await _rutinaService.obtenerEjerciciosRutina(id);

      final lista = <Map<String, dynamic>>[];

      for (final registro in datos) {
        final datosEjercicio = registro['ejercicios'];

        if (datosEjercicio is! Map) {
          throw Exception('No se pudo consultar un ejercicio asociado');
        }

        final ejercicio = Ejercicio.fromJson(
          Map<String, dynamic>.from(datosEjercicio),
        );

        lista.add({
          'orden': registro['orden'],
          'series': registro['series'],
          'repeticiones': registro['repeticiones'],
          'ejercicio': ejercicio,
        });
      }
      lista.sort((a, b) => (a['orden'] as int).compareTo(b['orden'] as int));
      if (!mounted) return;

      setState(() {
        ejercicios = lista;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No se pudieron cargar los ejercicios';
      });

      debugPrint('Error al cargar ejercicios de la rutina: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final rutina = widget.rutina;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Detalle de rutina'),
        backgroundColor: oscuro,
        foregroundColor: Colors.white,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: RefreshIndicator(
        color: verde,
        onRefresh: cargarEjercicios,

        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),

          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),

              child: Image.asset(
                widget.imagen,
                width: double.infinity,
                fit: BoxFit.fitWidth,

                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 350,
                    color: oscuro,

                    child: const Center(
                      child: Icon(Icons.sports_tennis, size: 90, color: verde),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            Text(
              rutina.nombre,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: oscuro,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(Icons.timer_outlined, color: verde, size: 20),

                const SizedBox(width: 6),

                Text(
                  '${rutina.duracionMinutos} min',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(width: 18),

                const Icon(Icons.bar_chart, color: verde, size: 20),

                const SizedBox(width: 6),

                Expanded(
                  child: Text(
                    widget.nivel,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              'Objetivo del entrenamiento',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: oscuro,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              rutina.descripcion,
              style: const TextStyle(fontSize: 15, height: 1.5, color: oscuro),
            ),

            const SizedBox(height: 30),

            const Text(
              '¿Qué vas a practicar?',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: oscuro,
              ),
            ),

            const SizedBox(height: 15),

            if (cargando)
              const Padding(
                padding: EdgeInsets.all(30),

                child: Center(child: CircularProgressIndicator(color: verde)),
              )
            else if (error != null)
              Column(
                children: [
                  const Icon(Icons.error_outline, color: Colors.grey, size: 45),

                  const SizedBox(height: 10),

                  Text(error!, textAlign: TextAlign.center),

                  const SizedBox(height: 15),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: verde,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: cargarEjercicios,
                    child: const Text('Reintentar'),
                  ),
                ],
              )
            else if (ejercicios.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: tarjeta,
                  borderRadius: BorderRadius.circular(18),
                ),

                child: const Text(
                  'Esta rutina todavía no tiene ejercicios asociados.',
                  textAlign: TextAlign.center,
                ),
              )
            else ...[
              Text(
                '${ejercicios.length} ejercicios',
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              ...ejercicios.map((registro) {
                return tarjetaEjercicio(registro);
              }),
            ],

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget tarjetaEjercicio(Map<String, dynamic> registro) {
    final ejercicio = registro['ejercicio'] as Ejercicio;

    final orden = registro['orden'];
    final series = registro['series'];
    final repeticiones = registro['repeticiones'];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,

            decoration: BoxDecoration(
              color: oscuro,
              borderRadius: BorderRadius.circular(12),
            ),

            child: Text(
              '$orden',
              style: const TextStyle(
                color: verde,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  ejercicio.nombre,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: oscuro,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${ejercicio.duracionMinutos} minutos',
                  style: const TextStyle(
                    color: Color(0xFF438C18),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,

                  children: [
                    indicador(Icons.repeat, '$series series'),

                    indicador(
                      Icons.fitness_center,
                      '$repeticiones repeticiones',
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text(
                  ejercicio.descripcion,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: oscuro,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget indicador(IconData icono, String texto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),

      decoration: BoxDecoration(
        color: const Color(0xFFDDF5CD),
        borderRadius: BorderRadius.circular(10),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          Icon(icono, size: 16, color: oscuro),

          const SizedBox(width: 5),

          Text(
            texto,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: oscuro,
            ),
          ),
        ],
      ),
    );
  }
}
