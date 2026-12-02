import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/entrenamiento.dart';
import '../services/entrenamiento_service.dart';
import '../services/ejercicio_service.dart';

class TrainingScreen extends StatefulWidget {
  final String nombre;
  final String nivel;
  final String duracion;
  final String descripcion;
  final int? ejercicioId;

  const TrainingScreen({
    super.key,
    required this.nombre,
    required this.nivel,
    required this.duracion,
    required this.descripcion,
    this.ejercicioId,
  });

  @override
  State<TrainingScreen> createState() =>
      _TrainingScreenState();
}

class _TrainingScreenState extends State<TrainingScreen> {
  static const Color verde = Color(0xFF91E84A);
  static const Color oscuro = Color(0xFF001015);

  final EntrenamientoService _entrenamientoService =
      EntrenamientoService();

  final EjercicioService _ejercicioService =
      EjercicioService();

  final Stopwatch cronometro = Stopwatch();

  Timer? temporizador;

  late int segundosTotales;
  late int segundosRestantes;

  DateTime? fechaInicio;
  int? entrenamientoId;

  bool entrenando = false;
  bool completado = false;
  bool guardando = false;
  bool ejercicioRegistrado = false;
  bool finalizacionPendiente = false;

  @override
  void initState() {
    super.initState();

    final minutos = int.tryParse(
          widget.duracion.split(' ').first,
        ) ??
        5;

    segundosTotales = (minutos > 0 ? minutos : 5) * 60;
    segundosRestantes = segundosTotales;
  }

  int get segundosRealizados {
    return cronometro.elapsed.inSeconds
        .clamp(0, segundosTotales)
        .toInt();
  }

  int get minutosRealizados {
    return segundosRealizados ~/ 60;
  }

  String get tiempoFormateado {
    final minutos = segundosRestantes ~/ 60;
    final segundos = segundosRestantes % 60;

    return '${minutos.toString().padLeft(2, '0')}:'
        '${segundos.toString().padLeft(2, '0')}';
  }

  double get progreso {
    if (segundosTotales == 0) return 0;

    return (segundosTotales - segundosRestantes) /
        segundosTotales;
  }

  // INICIAR O REANUDAR ENTRENAMIENTO
  void iniciarEntrenamiento() {
    if (entrenando ||
        completado ||
        guardando ||
        finalizacionPendiente) {
      return;
    }

    fechaInicio ??= DateTime.now();

    cronometro.start();

    setState(() {
      entrenando = true;
    });

    temporizador?.cancel();

    temporizador = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        setState(() {
          segundosRestantes =
              segundosTotales - segundosRealizados;
        });

        if (segundosRestantes <= 0) {
          timer.cancel();
          finalizarEntrenamiento();
        }
      },
    );
  }

  // PAUSAR ENTRENAMIENTO
  void pausarEntrenamiento() {
    temporizador?.cancel();
    cronometro.stop();

    setState(() {
      entrenando = false;
      segundosRestantes =
          segundosTotales - segundosRealizados;
    });
  }

  // REINICIAR ENTRENAMIENTO
  Future<void> reiniciarEntrenamiento() async {
    if (guardando ||
        completado ||
        finalizacionPendiente) {
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reiniciar entrenamiento'),
          content: const Text(
            'Se perderá el tiempo acumulado. '
            '¿Deseas reiniciar el ejercicio?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: verde,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Reiniciar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    temporizador?.cancel();
    cronometro.stop();
    cronometro.reset();

    setState(() {
      segundosRestantes = segundosTotales;
      entrenando = false;
      completado = false;
      fechaInicio = null;
    });
  }

  // OBTENER ID DEL EJERCICIO
  Future<int> obtenerEjercicioId() async {
    if (widget.ejercicioId != null) {
      return widget.ejercicioId!;
    }

    final ejercicios =
        await _ejercicioService.obtenerEjercicios();

    final coincidencias = ejercicios.where(
      (ejercicio) =>
          ejercicio.nombre.trim().toLowerCase() ==
          widget.nombre.trim().toLowerCase(),
    ).toList();

    if (coincidencias.length != 1 ||
        coincidencias.first.id == null) {
      throw Exception(
        'No se pudo identificar el ejercicio',
      );
    }

    return coincidencias.first.id!;
  }

  // FINALIZAR ENTRENAMIENTO
  Future<void> finalizarEntrenamiento() async {
    if (guardando || completado) return;

    if (fechaInicio == null) {
      mostrarMensaje(
        'Primero debes iniciar el entrenamiento.',
        Colors.orange,
      );
      return;
    }

    temporizador?.cancel();
    cronometro.stop();

    setState(() {
      entrenando = false;
      segundosRestantes =
          segundosTotales - segundosRealizados;
    });

    if (segundosRealizados < 60) {
      mostrarMensaje(
        'Realiza al menos un minuto de entrenamiento.',
        Colors.orange,
      );
      return;
    }

    setState(() {
      guardando = true;
      finalizacionPendiente = true;
    });

    try {
      final usuario =
          Supabase.instance.client.auth.currentUser;

      if (usuario == null) {
        throw Exception('No hay una sesión activa');
      }

      final ejercicioId = await obtenerEjercicioId();

      final minutos = minutosRealizados;

      // CREAR REGISTRO DEL ENTRENAMIENTO
      if (entrenamientoId == null) {
        final entrenamiento = Entrenamiento(
          usuarioId: usuario.id,
          rutinaId: null,
          fechaInicio: fechaInicio!,
          duracionMinutos: minutos,
          estado: 'En progreso',
          observaciones: 'Ejercicio: ${widget.nombre}',
        );

        entrenamientoId =
            await _entrenamientoService.crearEntrenamiento(
          entrenamiento,
        );
      }

      // REGISTRAR EL EJERCICIO REALIZADO
      if (!ejercicioRegistrado) {
        await _entrenamientoService.registrarEjercicio(
          entrenamientoId: entrenamientoId!,
          ejercicioId: ejercicioId,
          duracionMinutos: minutos,
          series: 0,
          repeticiones: 0,
        );

        ejercicioRegistrado = true;
      }

      // ACTUALIZAR ESTADO DEL ENTRENAMIENTO
      await _entrenamientoService.finalizarEntrenamiento(
        entrenamientoId!,
        minutos,
      );

      if (!mounted) return;

      setState(() {
        completado = true;
        guardando = false;
        finalizacionPendiente = false;
      });

      mostrarFinalizacion();

    } catch (e) {
      if (!mounted) return;

      setState(() {
        guardando = false;
      });

      mostrarMensaje(
        'No se pudo guardar el entrenamiento. '
        'Presiona Reintentar guardado.',
        Colors.red,
      );

      debugPrint(
        'Error al guardar entrenamiento: $e',
      );
    }
  }

  // MOSTRAR MENSAJES
  void mostrarMensaje(String mensaje, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: color,
        content: Text(mensaje),
      ),
    );
  }

  // MOSTRAR ENTRENAMIENTO COMPLETADO
  void mostrarFinalizacion() {
    showDialog(
      context: context,
      barrierDismissible: false,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),

          title: const Column(
            children: [
              Icon(
                Icons.emoji_events,
                color: verde,
                size: 75,
              ),

              SizedBox(height: 15),

              Text(
                '¡Entrenamiento completado!',
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Text(
                'Has finalizado el ejercicio '
                '"${widget.nombre}".',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4F8),
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Column(
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      color: oscuro,
                      size: 35,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '$minutosRealizados min',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: oscuro,
                      ),
                    ),

                    const Text(
                      'Tiempo entrenado',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Icon(
                Icons.cloud_done,
                color: Colors.green,
                size: 35,
              ),

              const SizedBox(height: 8),

              const Text(
                'Entrenamiento guardado correctamente',
                textAlign: TextAlign.center,

                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                '¡Sigue entrenando para mejorar tu nivel!',
                textAlign: TextAlign.center,
              ),
            ],
          ),

          actions: [
            SizedBox(
              width: double.infinity,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: verde,
                  foregroundColor: Colors.black,
                ),

                onPressed: () {
                  Navigator.pop(dialogContext);

                  if (mounted) {
                    Navigator.pop(context, true);
                  }
                },

                child: const Text(
                  'Continuar',

                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // CONFIRMAR SALIDA
  Future<void> confirmarSalida() async {
    if (guardando) return;

    if (completado || fechaInicio == null) {
      Navigator.pop(context);
      return;
    }

    if (entrenando) {
      pausarEntrenamiento();
    }

    final salir = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Salir del entrenamiento'),

          content: Text(
            finalizacionPendiente
                ? 'El guardado no ha terminado. '
                  'Es recomendable reintentar antes de salir.'
                : 'El entrenamiento todavía no se ha guardado. '
                  '¿Deseas salir?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text('Continuar'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text(
                'Salir',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (salir == true && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    temporizador?.cancel();
    cronometro.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !guardando &&
          (fechaInicio == null || completado),

      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !guardando) {
          confirmarSalida();
        }
      },

      child: Scaffold(
        backgroundColor: Colors.white,

        appBar: AppBar(
          backgroundColor: oscuro,
          foregroundColor: Colors.white,
          title: const Text('Entrenamiento'),
          centerTitle: true,

          leading: IconButton(
            onPressed: guardando
                ? null
                : confirmarSalida,

            icon: const Icon(
              Icons.arrow_back,
              color: Colors.white,
            ),
          ),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                // ENCABEZADO
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),

                  decoration: BoxDecoration(
                    color: oscuro,
                    borderRadius:
                        BorderRadius.circular(25),
                  ),

                  child: Column(
                    children: [
                      const Icon(
                        Icons.sports_tennis,
                        color: verde,
                        size: 75,
                      ),

                      const SizedBox(height: 20),

                      Text(
                        widget.nombre,
                        textAlign: TextAlign.center,

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        '${widget.nivel} • ${widget.duracion}',

                        style: const TextStyle(
                          color: verde,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // CRONOMETRO
                Center(
                  child: SizedBox(
                    width: 240,
                    height: 240,

                    child: Stack(
                      alignment: Alignment.center,

                      children: [
                        SizedBox(
                          width: 220,
                          height: 220,

                          child: CircularProgressIndicator(
                            value: progreso,
                            strokeWidth: 12,
                            backgroundColor:
                                Colors.grey.shade200,

                            valueColor:
                                const AlwaysStoppedAnimation<Color>(
                              verde,
                            ),
                          ),
                        ),

                        Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [
                            const Text(
                              'TIEMPO RESTANTE',

                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              tiempoFormateado,

                              style: const TextStyle(
                                color: oscuro,
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              '${(progreso * 100).round()}%',

                              style: const TextStyle(
                                color: verde,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // ESTADO DEL ENTRENAMIENTO
                Center(
                  child: Text(
                    completado
                        ? 'Entrenamiento completado'
                        : guardando
                            ? 'Guardando en Supabase...'
                            : finalizacionPendiente
                                ? 'Guardado pendiente'
                                : entrenando
                                    ? 'Entrenamiento en curso'
                                    : fechaInicio != null
                                        ? 'Entrenamiento pausado'
                                        : 'Listo para comenzar',

                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // INSTRUCCIONES
                const Text(
                  'Instrucciones',

                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: oscuro,
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4F8),
                    borderRadius:
                        BorderRadius.circular(18),
                  ),

                  child: Text(
                    widget.descripcion,

                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: oscuro,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // BOTON INICIAR / PAUSAR
                SizedBox(
                  width: double.infinity,
                  height: 58,

                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: verde,
                      foregroundColor: Colors.black,

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                    ),

                    onPressed: completado ||
                            guardando ||
                            finalizacionPendiente
                        ? null
                        : entrenando
                            ? pausarEntrenamiento
                            : iniciarEntrenamiento,

                    icon: Icon(
                      entrenando
                          ? Icons.pause
                          : Icons.play_arrow,
                    ),

                    label: Text(
                      entrenando
                          ? 'Pausar'
                          : fechaInicio != null
                              ? 'Reanudar entrenamiento'
                              : 'Iniciar entrenamiento',

                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // BOTON REINICIAR
                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: OutlinedButton.icon(
                    onPressed: guardando ||
                            completado ||
                            finalizacionPendiente
                        ? null
                        : reiniciarEntrenamiento,

                    icon: const Icon(Icons.refresh),

                    label: const Text('Reiniciar'),

                    style: OutlinedButton.styleFrom(
                      foregroundColor: oscuro,

                      side: const BorderSide(
                        color: oscuro,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // BOTON FINALIZAR
                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: TextButton.icon(
                    onPressed: completado ||
                            guardando ||
                            fechaInicio == null
                        ? null
                        : finalizarEntrenamiento,

                    icon: guardando
                        ? const SizedBox(
                            width: 22,
                            height: 22,

                            child:
                                CircularProgressIndicator(
                              strokeWidth: 3,
                              color: verde,
                            ),
                          )
                        : const Icon(
                            Icons.check_circle_outline,
                          ),

                    label: Text(
                      guardando
                          ? 'Guardando entrenamiento...'
                          : finalizacionPendiente
                              ? 'Reintentar guardado'
                              : 'Finalizar entrenamiento',
                    ),

                    style: TextButton.styleFrom(
                      foregroundColor: Colors.green,
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}