import 'package:flutter/material.dart';

import '../widgets/bottom_nav_bar.dart';
import '../services/ejercicio_service.dart';
import '../models/ejercicio.dart';

import 'home_screen.dart';
import 'training_screen.dart';
import 'exercise_form_screen.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  final Color verde = const Color(0xFF91E84A);
  final Color oscuro = const Color(0xFF001015);

  final EjercicioService _ejercicioService = EjercicioService();

  String busqueda = '';
  String nivelSeleccionado = 'Todos';
  String categoriaSeleccionada = 'Todos';

  List<Map<String, dynamic>> ejercicios = [];

  List<String> niveles = ['Todos'];
  List<String> categorias = ['Todos'];

  bool cargando = true;
  bool eliminando = false;
  String? error;

  @override
  void initState() {
    super.initState();
    cargarEjercicios();
  }

  // Consultar los ejercicios desde Supabase
  Future<void> cargarEjercicios() async {
    if (!mounted) return;

    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final listaEjercicios =
          await _ejercicioService.obtenerEjercicios();

      final listaCategorias =
          await _ejercicioService.obtenerCategorias();

      final listaNiveles =
          await _ejercicioService.obtenerNiveles();

      final mapaCategorias = {
        for (final categoria in listaCategorias)
          categoria.id: categoria.nombre,
      };

      final mapaNiveles = {
        for (final nivel in listaNiveles)
          nivel.id: nivel.nombre,
      };

      if (!mounted) return;

      setState(() {
        categorias = [
          'Todos',
          ...listaCategorias.map((c) => c.nombre),
        ];

        niveles = [
          'Todos',
          ...listaNiveles.map((n) => n.nombre),
        ];

        ejercicios = listaEjercicios.map((ejercicio) {
          final categoria =
              mapaCategorias[ejercicio.categoriaId] ??
                  'Sin categoría';

          return <String, dynamic>{
            'id': ejercicio.id,
            'nombre': ejercicio.nombre,
            'categoria': categoria,
            'nivel': mapaNiveles[ejercicio.nivelId] ??
                'Sin nivel',
            'duracion': '${ejercicio.duracionMinutos} min',
            'descripcion': ejercicio.descripcion,
            'icono': obtenerIcono(categoria),
            'modelo': ejercicio,
          };
        }).toList();

        if (!categorias.contains(categoriaSeleccionada)) {
          categoriaSeleccionada = 'Todos';
        }

        if (!niveles.contains(nivelSeleccionado)) {
          nivelSeleccionado = 'Todos';
        }

        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No se pudieron cargar los ejercicios';
      });

      debugPrint('Error al cargar ejercicios: $e');
    }
  }

  // Abrir formulario para agregar un ejercicio
  Future<void> agregarEjercicio() async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const ExerciseFormScreen(),
      ),
    );

    if (resultado == true && mounted) {
      setState(() {
        nivelSeleccionado = 'Todos';
        categoriaSeleccionada = 'Todos';
      });

      await cargarEjercicios();
    }
  }

  // Abrir formulario para editar un ejercicio
  Future<void> editarEjercicio(Ejercicio ejercicio) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ExerciseFormScreen(
          ejercicio: ejercicio,
        ),
      ),
    );

    if (resultado == true && mounted) {
      await cargarEjercicios();
    }
  }

  // Confirmar y eliminar un ejercicio
  Future<void> eliminarEjercicio(Ejercicio ejercicio) async {
    if (eliminando || ejercicio.id == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          icon: const Icon(
            Icons.warning_amber_rounded,
            color: Colors.red,
            size: 55,
          ),

          title: const Text(
            'Eliminar ejercicio',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          content: Text(
            '¿Estás seguro de eliminar "${ejercicio.nombre}"?\n\n'
            'Esta acción no se puede deshacer.',
            textAlign: TextAlign.center,
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                'Cancelar',
                style: TextStyle(color: oscuro),
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted || eliminando) {
      return;
    }

    setState(() {
      eliminando = true;
    });

    try {
      await _ejercicioService.eliminarEjercicio(
        ejercicio.id!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green.shade700,
          content: const Text(
            'Ejercicio eliminado correctamente',
          ),
        ),
      );

      await cargarEjercicios();

    } catch (e) {
      if (!mounted) return;

      final mensaje = e.toString().contains('23503')
          ? 'No puedes eliminar este ejercicio porque pertenece a una rutina o entrenamiento.'
          : 'No se pudo eliminar el ejercicio.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(mensaje),
        ),
      );

      debugPrint('Error al eliminar ejercicio: $e');

    } finally {
      if (mounted) {
        setState(() {
          eliminando = false;
        });
      }
    }
  }

  // Asignar iconos segun la categoria
  IconData obtenerIcono(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'volea':
        return Icons.sports_tennis;

      case 'bandeja':
        return Icons.sports_tennis;

      case 'smash':
        return Icons.flash_on;

      case 'defensa':
        return Icons.shield_outlined;

      case 'movimiento':
        return Icons.directions_run;

      default:
        return Icons.sports_tennis;
    }
  }

  // Filtrar ejercicios
  List<Map<String, dynamic>> get ejerciciosFiltrados {
    return ejercicios.where((ejercicio) {
      final coincideBusqueda = ejercicio['nombre']
          .toString()
          .toLowerCase()
          .contains(busqueda.toLowerCase().trim());

      final coincideNivel =
          nivelSeleccionado == 'Todos' ||
          ejercicio['nivel'] == nivelSeleccionado;

      final coincideCategoria =
          categoriaSeleccionada == 'Todos' ||
          ejercicio['categoria'] == categoriaSeleccionada;

      return coincideBusqueda &&
          coincideNivel &&
          coincideCategoria;
    }).toList();
  }

  // Regresar a inicio
  void regresarInicio() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      ),
      (route) => false,
    );
  }

  // Mostrar detalle del ejercicio
  void mostrarDetalle(Map<String, dynamic> ejercicio) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,

                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Container(
                    height: 100,
                    width: double.infinity,

                    decoration: BoxDecoration(
                      color: oscuro,
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: Icon(
                      ejercicio['icono'] as IconData,
                      color: verde,
                      size: 60,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    ejercicio['nombre'],
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    '${ejercicio['nivel']} • ${ejercicio['duracion']}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    '¿Cómo realizar este ejercicio?',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    ejercicio['descripcion'],
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verde,
                        foregroundColor: Colors.black,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),

                      onPressed: () {
                        Navigator.pop(context);

                        Navigator.push(
                          this.context,
                          MaterialPageRoute(
                            builder: (context) => TrainingScreen(
                              nombre: ejercicio['nombre'],
                              nivel: ejercicio['nivel'],
                              duracion: ejercicio['duracion'],
                              descripcion: ejercicio['descripcion'],
                            ),
                          ),
                        );
                      },

                      child: const Text(
                        'Comenzar entrenamiento',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Mostrar mensaje de error
  Widget mostrarError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            const Icon(
              Icons.error_outline,
              size: 50,
              color: Colors.grey,
            ),

            const SizedBox(height: 15),

            Text(
              error ?? 'Ocurrió un error',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),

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
        ),
      ),
    );
  }

  // Mostrar estado vacio
  Widget mostrarEstadoVacio() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,

        children: [
          Icon(
            Icons.sports_tennis,
            size: 65,
            color: Colors.grey.shade400,
          ),

          const SizedBox(height: 15),

          const Text(
            'No se encontraron ejercicios',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Prueba con otros filtros o agrega un ejercicio',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listaFiltrada = ejerciciosFiltrados;

    return Scaffold(
      backgroundColor: Colors.white,

      bottomNavigationBar: const PadelBottomNavBar(
        currentIndex: 1,
      ),

      // Boton para agregar ejercicios
      floatingActionButton: FloatingActionButton(
        backgroundColor: verde,
        foregroundColor: Colors.black,

        tooltip: 'Agregar ejercicio',

        onPressed: cargando || eliminando
            ? null
            : agregarEjercicio,

        child: const Icon(
          Icons.add,
          size: 32,
        ),
      ),

      // Encabezado
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: oscuro,
        toolbarHeight: 85,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
            size: 26,
          ),

          onPressed: regresarInicio,
        ),

        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              'Ejercicios',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              'Mejora tu juego cada día',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),

            child: Icon(
              Icons.sports_tennis,
              color: verde,
              size: 32,
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          // Buscador
          Padding(
            padding: const EdgeInsets.all(18),

            child: TextField(
              onChanged: (valor) {
                setState(() {
                  busqueda = valor;
                });
              },

              decoration: InputDecoration(
                hintText: 'Buscar ejercicios...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF0F4F8),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filtros por nivel
          SizedBox(
            height: 50,

            child: ListView(
              scrollDirection: Axis.horizontal,

              padding: const EdgeInsets.symmetric(
                horizontal: 18,
              ),

              children: niveles.map((nivel) {
                final seleccionado =
                    nivelSeleccionado == nivel;

                return Padding(
                  padding: const EdgeInsets.only(right: 10),

                  child: ChoiceChip(
                    label: Text(nivel),
                    selected: seleccionado,
                    selectedColor: verde,
                    backgroundColor: Colors.grey.shade200,
                    showCheckmark: false,

                    onSelected: (_) {
                      setState(() {
                        nivelSeleccionado = nivel;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 15),

          // Filtros por categoria
          SizedBox(
            height: 50,

            child: ListView(
              scrollDirection: Axis.horizontal,

              padding: const EdgeInsets.symmetric(
                horizontal: 18,
              ),

              children: categorias.map((categoria) {
                final seleccionado =
                    categoriaSeleccionada == categoria;

                return Padding(
                  padding: const EdgeInsets.only(right: 10),

                  child: ChoiceChip(
                    label: Text(categoria),
                    selected: seleccionado,
                    selectedColor: verde,
                    backgroundColor: Colors.grey.shade200,
                    showCheckmark: false,

                    onSelected: (_) {
                      setState(() {
                        categoriaSeleccionada = categoria;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 15),

          // Contador de ejercicios
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Text(
                  '${listaFiltrada.length} ejercicios',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                IconButton(
                  tooltip: 'Actualizar ejercicios',

                  onPressed: cargando || eliminando
                      ? null
                      : cargarEjercicios,

                  icon: Icon(
                    Icons.refresh,
                    color: oscuro,
                  ),
                ),
              ],
            ),
          ),

          // Indicador al eliminar
          if (eliminando)
            LinearProgressIndicator(
              color: verde,
            ),

          // Lista de ejercicios
          Expanded(
            child: cargando
                ? Center(
                    child: CircularProgressIndicator(
                      color: verde,
                    ),
                  )

                : error != null
                    ? mostrarError()

                    : listaFiltrada.isEmpty
                        ? mostrarEstadoVacio()

                        : RefreshIndicator(
                            color: verde,
                            onRefresh: cargarEjercicios,

                            child: ListView.builder(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),

                              padding: const EdgeInsets.fromLTRB(
                                18,
                                0,
                                18,
                                90,
                              ),

                              itemCount: listaFiltrada.length,

                              itemBuilder: (context, index) {
                                final ejercicio =
                                    listaFiltrada[index];

                                final modelo =
                                    ejercicio['modelo'] as Ejercicio;

                                return Container(
                                  margin: const EdgeInsets.only(
                                    bottom: 15,
                                  ),

                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0F4F8),
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),

                                  child: InkWell(
                                    borderRadius:
                                        BorderRadius.circular(20),

                                    onTap: () =>
                                        mostrarDetalle(ejercicio),

                                    child: Padding(
                                      padding:
                                          const EdgeInsets.all(14),

                                      child: Row(
                                        children: [
                                          // Icono del ejercicio
                                          Container(
                                            width: 85,
                                            height: 95,

                                            decoration: BoxDecoration(
                                              color: oscuro,
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                            ),

                                            child: Icon(
                                              ejercicio['icono']
                                                  as IconData,
                                              color: verde,
                                              size: 45,
                                            ),
                                          ),

                                          const SizedBox(width: 15),

                                          // Informacion
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,

                                              children: [
                                                Text(
                                                  ejercicio['nombre'],
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.bold,
                                                  ),
                                                ),

                                                const SizedBox(height: 8),

                                                Text(
                                                  '${ejercicio['duracion']} • ${ejercicio['nivel']}',
                                                  style: const TextStyle(
                                                    color: Colors.grey,
                                                    fontSize: 13,
                                                  ),
                                                ),

                                                const SizedBox(height: 12),

                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 14,
                                                    vertical: 7,
                                                  ),

                                                  decoration: BoxDecoration(
                                                    color: verde,
                                                    borderRadius:
                                                        BorderRadius.circular(10),
                                                  ),

                                                  child: const Center(
                                                    child: Text(
                                                      'Ver ejercicio',
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          const SizedBox(width: 5),

                                          // Botones de editar y eliminar
                                          Column(
                                            children: [
                                              IconButton(
                                                tooltip: 'Editar ejercicio',

                                                onPressed: eliminando
                                                    ? null
                                                    : () {
                                                        editarEjercicio(
                                                          modelo,
                                                        );
                                                      },

                                                icon: Icon(
                                                  Icons.edit_outlined,
                                                  color: oscuro,
                                                  size: 23,
                                                ),
                                              ),

                                              IconButton(
                                                tooltip: 'Eliminar ejercicio',

                                                onPressed: eliminando
                                                    ? null
                                                    : () {
                                                        eliminarEjercicio(
                                                          modelo,
                                                        );
                                                      },

                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                  color: Colors.red,
                                                  size: 25,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}