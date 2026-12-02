import 'package:flutter/material.dart';

import 'exercises_screen.dart';
import 'training_screen.dart';

import '../widgets/bottom_nav_bar.dart';

import '../models/usuario.dart';
import '../models/ejercicio.dart';
import '../models/categoria.dart';

import '../services/usuario_service.dart';
import '../services/ejercicio_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color verde = Color(0xFF91E650);
  static const Color oscuro = Color(0xFF020D12);
  static const Color azul = Color(0xFF003B5B);
  static const Color gris = Color(0xFFEEF3F9);

  final UsuarioService _usuarioService = UsuarioService();
  final EjercicioService _ejercicioService = EjercicioService();

  Usuario? usuario;
  Ejercicio? ejercicioRecomendado;

  List<Categoria> categorias = [];

  String nombreNivel = '';
  String nivelRecomendado = '';

  bool cargando = true;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  // Consultar los datos del usuario y los ejercicios
  Future<void> cargarDatos() async {
    if (!mounted) return;

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final perfil =
          await _usuarioService.obtenerUsuarioActual();

      final nivel =
          await _usuarioService.obtenerNivel(perfil.nivelId);

      final listaCategorias =
          await _ejercicioService.obtenerCategorias();

      final ejercicios =
          await _ejercicioService.obtenerPorNivel(
        perfil.nivelId,
      );

      Ejercicio? recomendado;

      if (ejercicios.isNotEmpty) {
        // Conservar la bandeja como recomendacion
        // cuando corresponda al nivel del jugador
        recomendado = ejercicios.firstWhere(
          (e) => e.nombre.toLowerCase() ==
              'bandeja con desplazamiento',
          orElse: () => ejercicios.first,
        );
      }

      if (!mounted) return;

      setState(() {
        usuario = perfil;
        nombreNivel = nivel.nombre;
        categorias = listaCategorias;
        ejercicioRecomendado = recomendado;
        nivelRecomendado = nivel.nombre;
        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No se pudo cargar la información';
      });

      debugPrint('Error al cargar inicio: $e');
    }
  }

  // Abrir la pantalla de ejercicios
  void abrirEjercicios(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ExercisesScreen(),
      ),
    );
  }

  // Abrir el entrenamiento recomendado
  void abrirEntrenamiento(BuildContext context) {
    final ejercicio = ejercicioRecomendado;

    if (ejercicio == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TrainingScreen(
          nombre: ejercicio.nombre,
          nivel: nivelRecomendado,
          duracion: '${ejercicio.duracionMinutos} min',
          descripcion: ejercicio.descripcion,
        ),
      ),
    );
  }

  // Iconos de las categorias
  IconData obtenerIcono(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'volea':
        return Icons.sports_tennis;

      case 'bandeja':
        return Icons.sports_tennis;

      case 'smash':
        return Icons.sports_tennis;

      case 'defensa':
        return Icons.adjust;

      case 'movimiento':
        return Icons.directions_run;

      default:
        return Icons.sports_tennis;
    }
  }

  // Colores originales de las categorias
  Color obtenerColor(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'volea':
      case 'bandeja':
        return verde;

      case 'smash':
        return const Color(0xFF9CE8F5);

      case 'defensa':
      case 'movimiento':
        return const Color(0xFFC5DFFF);

      default:
        return verde;
    }
  }

  // Mostrar un mensaje cuando ocurre un error
  Widget mostrarError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.grey,
            ),

            const SizedBox(height: 15),

            Text(
              error ?? 'Ocurrió un error',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: verde,
                foregroundColor: oscuro,
              ),
              onPressed: cargarDatos,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  // Tarjeta del entrenamiento recomendado
  Widget mostrarRecomendacion() {
    final ejercicio = ejercicioRecomendado;

    if (ejercicio == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: gris,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          'No hay ejercicios disponibles para tu nivel.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: gris,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        children: [
          Container(
            width: 100,
            height: 115,

            decoration: BoxDecoration(
              color: azul,
              borderRadius: BorderRadius.circular(12),
            ),

            child: const Icon(
              Icons.sports_tennis,
              color: verde,
              size: 55,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  ejercicio.nombre,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF23384B),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '${ejercicio.duracionMinutos} min • $nivelRecomendado',
                  style: const TextStyle(
                    color: Color(0xFF668090),
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 34,

                  child: ElevatedButton(
                    onPressed: () {
                      abrirEntrenamiento(context);
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: verde,
                      foregroundColor: oscuro,
                      padding: EdgeInsets.zero,

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                    ),

                    child: const Text(
                      'Comenzar',
                      style: TextStyle(
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: oscuro,

      bottomNavigationBar: const PadelBottomNavBar(
        currentIndex: 0,
      ),

      body: SafeArea(
        child: Column(
          children: [

            // ENCABEZADO
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20,
              ),

              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFFB5E3FF),

                    child: Icon(
                      Icons.person,
                      size: 35,
                      color: Color(0xFF23384B),
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Text(
                          cargando
                              ? 'Cargando...'
                              : usuario != null
                                  ? 'Hola, ${usuario!.nombre}'
                                  : 'Hola, jugador',

                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          nombreNivel,

                          style: const TextStyle(
                            color: verde,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: () {},

                    icon: const Icon(
                      Icons.notifications_none,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // CONTENIDO PRINCIPAL
            Expanded(
              child: Container(
                width: double.infinity,

                decoration: const BoxDecoration(
                  color: Colors.white,

                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),

                child: cargando
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: verde,
                        ),
                      )

                    : error != null
                        ? mostrarError()

                        : RefreshIndicator(
                            color: verde,
                            onRefresh: cargarDatos,

                            child: SingleChildScrollView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),

                              padding: const EdgeInsets.all(18),

                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                children: [

                                  // BANNER PRINCIPAL
                                  Container(
                                    width: double.infinity,
                                    height: 170,

                                    padding:
                                        const EdgeInsets.all(20),

                                    decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(20),

                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF003B5B),
                                          Color(0xFF020D12),
                                        ],
                                      ),
                                    ),

                                    child: Row(
                                      children: [
                                        const Expanded(
                                          child: Text(
                                            'Entrena hoy,\nuna mejor versión de ti.',

                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 22,
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 10),

                                        // LOGO ORIGINAL
                                        Image.asset(
                                          'assets/images/logo.png',
                                          width: 150,
                                          height: 130,
                                          fit: BoxFit.contain,

                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return const Icon(
                                              Icons.sports_tennis,
                                              color: verde,
                                              size: 65,
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 30),

                                  const Text(
                                    '¿Qué quieres mejorar?',

                                    style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF23384B),
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  // CATEGORIAS DESDE SUPABASE
                                  if (categorias.isEmpty)
                                    const Text(
                                      'No hay categorías disponibles',
                                    )
                                  else
                                    SingleChildScrollView(
                                      scrollDirection:
                                          Axis.horizontal,

                                      child: Row(
                                        children: categorias.map(
                                          (categoria) {
                                            return CategoriaCard(
                                              nombre: categoria.nombre,

                                              icono: obtenerIcono(
                                                categoria.nombre,
                                              ),

                                              color: obtenerColor(
                                                categoria.nombre,
                                              ),

                                              onTap: () =>
                                                  abrirEjercicios(
                                                context,
                                              ),
                                            );
                                          },
                                        ).toList(),
                                      ),
                                    ),

                                  const SizedBox(height: 40),

                                  const Text(
                                    'Entrenamiento recomendado',

                                    style: TextStyle(
                                      fontSize: 21,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF23384B),
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  // RECOMENDACION DESDE SUPABASE
                                  mostrarRecomendacion(),

                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// TARJETAS DE CATEGORIAS
class CategoriaCard extends StatelessWidget {
  final String nombre;
  final IconData icono;
  final Color color;
  final VoidCallback onTap;

  const CategoriaCard({
    super.key,
    required this.nombre,
    required this.icono,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),

        child: Column(
          children: [
            Container(
              width: 65,
              height: 65,

              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(15),
              ),

              child: Icon(
                icono,
                size: 30,
                color: const Color(0xFF020D12),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              nombre,

              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF23384B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}