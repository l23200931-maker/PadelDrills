import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/bottom_nav_bar.dart';
import '../models/entrenamiento.dart';
import '../services/entrenamiento_service.dart';
import '../services/ejercicio_service.dart';
import '../services/rutina_service.dart';

import 'home_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const Color verde = Color(0xFF8BE83F);
  static const Color oscuro = Color(0xFF001116);
  static const Color tarjeta = Color(0xFFF0F4F8);

  final EntrenamientoService _entrenamientoService =
      EntrenamientoService();

  final EjercicioService _ejercicioService =
      EjercicioService();

  final RutinaService _rutinaService =
      RutinaService();

  final supabase = Supabase.instance.client;

  List<Entrenamiento> entrenamientos = [];

  Map<String, int> habilidades = {};
  Map<int, String> nombresRutinas = {};

  List<int> actividadSemanal = List.filled(7, 0);

  int totalEntrenamientos = 0;
  int minutosTotales = 0;
  int rachaActual = 0;
  int entrenamientosSemana = 0;
  int totalEjercicios = 0;

  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarProgreso();
  }

  // ==========================================
  // CARGAR INFORMACION DESDE SUPABASE
  // ==========================================

  Future<void> cargarProgreso() async {
    if (!mounted) return;

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final usuario = supabase.auth.currentUser;

      if (usuario == null) {
        throw Exception('No hay una sesión activa');
      }

      final datos =
          await _entrenamientoService.obtenerEntrenamientos();

      final completados = datos.where((entrenamiento) {
        return entrenamiento.estado.toLowerCase().trim() ==
            'completado';
      }).toList();

      completados.sort(
        (a, b) => b.fechaInicio.compareTo(a.fechaInicio),
      );

      final categorias =
          await _ejercicioService.obtenerCategorias();

      final ejercicios =
          await _ejercicioService.obtenerEjercicios();

      final rutinas =
          await _rutinaService.obtenerRutinas();

      final mapaCategorias = {
        for (final categoria in categorias)
          categoria.id: categoria.nombre,
      };

      final mapaEjercicios = {
        for (final ejercicio in ejercicios)
          ejercicio.id: ejercicio.categoriaId,
      };

      final mapaRutinas = <int, String>{
        for (final rutina in rutinas)
          if (rutina.id != null)
            rutina.id!: rutina.nombre,
      };

      final conteoHabilidades = <String, int>{
        for (final categoria in categorias)
          categoria.nombre: 0,
      };

      int minutos = 0;
      int cantidadEjercicios = 0;

      final ahora = DateTime.now();

      final hoy = DateTime(
        ahora.year,
        ahora.month,
        ahora.day,
      );

      final inicioSemana = DateTime(
        hoy.year,
        hoy.month,
        hoy.day - (hoy.weekday - 1),
      );

      final finSemana = DateTime(
        inicioSemana.year,
        inicioSemana.month,
        inicioSemana.day + 7,
      );

      final semana = List<int>.filled(7, 0);

      final diasEntrenados = <String>{};

      final idsEntrenamientos = <int>[];

      for (final entrenamiento in completados) {
        minutos += entrenamiento.duracionMinutos ?? 0;

        if (entrenamiento.id != null) {
          idsEntrenamientos.add(entrenamiento.id!);
        }

        final fecha = entrenamiento.fechaInicio.toLocal();

        final dia = DateTime(
          fecha.year,
          fecha.month,
          fecha.day,
        );

        diasEntrenados.add(claveFecha(dia));

        if (!dia.isBefore(inicioSemana) &&
            dia.isBefore(finSemana)) {
          semana[dia.weekday - 1]++;
        }
      }

      // CONSULTAR EJERCICIOS REALIZADOS

      if (idsEntrenamientos.isNotEmpty) {
        final registros = await supabase
            .from('entrenamiento_ejercicios')
            .select('ejercicio_id, completado')
            .inFilter(
              'entrenamiento_id',
              idsEntrenamientos,
            )
            .eq('completado', true);

        for (final registro in registros) {
          final ejercicioId = registro['ejercicio_id'];

          final categoriaId =
              mapaEjercicios[ejercicioId];

          final nombreCategoria =
              mapaCategorias[categoriaId];

          if (nombreCategoria != null) {
            conteoHabilidades[nombreCategoria] =
                (conteoHabilidades[nombreCategoria] ?? 0) + 1;

            cantidadEjercicios++;
          }
        }
      }

      // CALCULAR RACHA ACTUAL

      int racha = 0;
      DateTime fechaRacha = hoy;

      if (!diasEntrenados.contains(
        claveFecha(fechaRacha),
      )) {
        fechaRacha = DateTime(
          hoy.year,
          hoy.month,
          hoy.day - 1,
        );
      }

      while (
        diasEntrenados.contains(claveFecha(fechaRacha))
      ) {
        racha++;

        fechaRacha = DateTime(
          fechaRacha.year,
          fechaRacha.month,
          fechaRacha.day - 1,
        );
      }

      if (!mounted) return;

      setState(() {
        entrenamientos = completados;

        totalEntrenamientos = completados.length;
        minutosTotales = minutos;
        rachaActual = racha;

        actividadSemanal = semana;

        entrenamientosSemana = semana.fold<int>(
          0,
          (total, cantidad) => total + cantidad,
        );

        habilidades = conteoHabilidades;
        totalEjercicios = cantidadEjercicios;
        nombresRutinas = mapaRutinas;

        cargando = false;
      });

    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No se pudo cargar tu progreso';
      });

      debugPrint('Error al cargar progreso: $e');
    }
  }

  // ==========================================
  // FORMATEAR FECHAS Y TIEMPO
  // ==========================================

  String claveFecha(DateTime fecha) {
    return '${fecha.year}-${fecha.month}-${fecha.day}';
  }

  String formatearFecha(DateTime fecha) {
    final local = fecha.toLocal();

    final dia = local.day.toString().padLeft(2, '0');
    final mes = local.month.toString().padLeft(2, '0');

    return '$dia/$mes/${local.year}';
  }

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

  String nombreEntrenamiento(
    Entrenamiento entrenamiento,
  ) {
    final rutinaId = entrenamiento.rutinaId;

    if (rutinaId != null) {
      return nombresRutinas[rutinaId] ??
          'Rutina de entrenamiento';
    }

    final observaciones =
        entrenamiento.observaciones ?? '';

    if (observaciones.startsWith('Ejercicio: ')) {
      return observaciones
          .replaceFirst('Ejercicio: ', '')
          .trim();
    }

    return 'Entrenamiento individual';
  }

  // ==========================================
  // REGRESAR A INICIO
  // ==========================================

  void regresarInicio() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      ),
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
            const Icon(
              Icons.error_outline,
              color: Colors.grey,
              size: 60,
            ),

            const SizedBox(height: 15),

            Text(
              error ?? 'Ocurrió un error',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: verde,
                foregroundColor: Colors.black,
              ),

              onPressed: cargarProgreso,

              child: const Text('Reintentar'),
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

      bottomNavigationBar: const PadelBottomNavBar(
        currentIndex: 3,
      ),

      appBar: AppBar(
        backgroundColor: oscuro,
        foregroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading: false,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: 26,
          ),

          onPressed: regresarInicio,
        ),

        title: const Text('Mi progreso'),

        actions: [
          IconButton(
            tooltip: 'Actualizar progreso',

            onPressed: cargando
                ? null
                : cargarProgreso,

            icon: const Icon(
              Icons.refresh,
              color: Colors.white,
            ),
          ),
        ],
      ),

      body: cargando
          ? const Center(
              child: CircularProgressIndicator(
                color: verde,
              ),
            )

          : error != null
              ? mostrarError()

              : RefreshIndicator(
                  color: verde,
                  onRefresh: cargarProgreso,

                  child: ListView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),

                    padding: const EdgeInsets.all(20),

                    children: [
                      const Text(
                        'Tu evolución en la cancha',

                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: oscuro,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Cada entrenamiento te acerca a tu mejor versión.',

                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ESTADISTICAS REALES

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

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _estadistica(
                              Icons.local_fire_department,
                              '$rachaActual días',
                              'Racha actual',
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: _estadistica(
                              Icons.trending_up,
                              '$entrenamientosSemana',
                              'Esta semana',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      const Text(
                        'Actividad semanal',

                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: oscuro,
                        ),
                      ),

                      const SizedBox(height: 15),

                      mostrarGraficaSemanal(),

                      const SizedBox(height: 30),

                      const Text(
                        'Práctica por habilidad',

                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: oscuro,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Distribución de tus ejercicios realizados por categoría.',

                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (habilidades.isEmpty)
                        const Text(
                          'No hay categorías disponibles.',
                        )

                      else ...habilidades.entries.map(
                        (habilidad) {
                          final porcentaje =
                              totalEjercicios == 0
                                  ? 0.0
                                  : habilidad.value /
                                      totalEjercicios;

                          return _habilidad(
                            habilidad.key,
                            porcentaje,
                            habilidad.value,
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // HISTORIAL

                      const Text(
                        'Historial de entrenamientos',

                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: oscuro,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        '$totalEntrenamientos entrenamientos completados',

                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 20),

                      if (entrenamientos.isEmpty)
                        mostrarEstadoVacio()

                      else ...entrenamientos.map(
                        (entrenamiento) {
                          return tarjetaEntrenamiento(
                            entrenamiento,
                          );
                        },
                      ),

                      const SizedBox(height: 30),

                      // MENSAJE MOTIVACIONAL

                      Container(
                        padding: const EdgeInsets.all(25),

                        decoration: BoxDecoration(
                          color: oscuro,
                          borderRadius:
                              BorderRadius.circular(20),
                        ),

                        child: const Column(
                          children: [
                            Icon(
                              Icons.emoji_events,
                              color: verde,
                              size: 55,
                            ),

                            SizedBox(height: 12),

                            Text(
                              '¡Sigue mejorando!',

                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 10),

                            Text(
                              'La constancia es la clave para convertirte '
                              'en un mejor jugador de pádel.',

                              textAlign: TextAlign.center,

                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
    );
  }

  // ==========================================
  // TARJETAS DE ESTADISTICAS
  // ==========================================

  Widget _estadistica(
    IconData icono,
    String valor,
    String titulo,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 22,
        horizontal: 10,
      ),

      decoration: BoxDecoration(
        color: tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        children: [
          Icon(
            icono,
            color: verde,
            size: 35,
          ),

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

            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // GRAFICA SEMANAL DINAMICA
  // ==========================================

  Widget mostrarGraficaSemanal() {
    const dias = [
      'L',
      'M',
      'M',
      'J',
      'V',
      'S',
      'D',
    ];

    int maximo = 1;

    for (final cantidad in actividadSemanal) {
      if (cantidad > maximo) {
        maximo = cantidad;
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: tarjeta,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        children: [
          const Text(
            'Entrenamientos de la semana',

            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '$entrenamientosSemana entrenamientos',

            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 180,

            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment:
                  MainAxisAlignment.spaceAround,

              children: List.generate(7, (index) {
                final cantidad =
                    actividadSemanal[index];

                final altura = cantidad == 0
                    ? 5.0
                    : (cantidad / maximo) * 125;

                return Expanded(
                  child: _barra(
                    dias[index],
                    altura,
                    cantidad,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BARRA DE LA GRAFICA
  // ==========================================

  Widget _barra(
    String dia,
    double altura,
    int cantidad,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,

      children: [
        Text(
          '$cantidad',

          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: oscuro,
          ),
        ),

        const SizedBox(height: 5),

        Container(
          width: 27,
          height: altura,

          decoration: BoxDecoration(
            color: cantidad == 0
                ? Colors.grey.shade300
                : verde,

            borderRadius: BorderRadius.circular(8),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          dia,

          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // DISTRIBUCION POR HABILIDAD
  // ==========================================

  Widget _habilidad(
    String nombre,
    double progreso,
    int cantidad,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),

      child: Column(
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

            children: [
              Expanded(
                child: Text(
                  nombre,

                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              Text(
                '$cantidad ej. • ${(progreso * 100).round()}%',

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: oscuro,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: LinearProgressIndicator(
              value: progreso,
              minHeight: 12,
              backgroundColor: tarjeta,

              valueColor:
                  const AlwaysStoppedAnimation<Color>(
                verde,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TARJETA DEL HISTORIAL
  // ==========================================

  Widget tarjetaEntrenamiento(
    Entrenamiento entrenamiento,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,

            decoration: BoxDecoration(
              color: oscuro,
              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(
              entrenamiento.rutinaId != null
                  ? Icons.fitness_center
                  : Icons.sports_tennis,

              color: verde,
              size: 30,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  nombreEntrenamiento(entrenamiento),

                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: oscuro,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  formatearFecha(
                    entrenamiento.fechaInicio,
                  ),

                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  formatearTiempo(
                    entrenamiento.duracionMinutos ?? 0,
                  ),

                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF438C18),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 25,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ESTADO SIN ENTRENAMIENTOS
  // ==========================================

  Widget mostrarEstadoVacio() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: tarjeta,
        borderRadius: BorderRadius.circular(18),
      ),

      child: const Column(
        children: [
          Icon(
            Icons.history,
            size: 55,
            color: Colors.grey,
          ),

          SizedBox(height: 15),

          Text(
            'Todavía no tienes entrenamientos',

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: oscuro,
            ),
          ),

          SizedBox(height: 10),

          Text(
            'Completa tu primer ejercicio para comenzar '
            'a registrar tu progreso.',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}