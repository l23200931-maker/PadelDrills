import 'package:flutter/material.dart';

import '../models/ejercicio.dart';
import '../models/categoria.dart';
import '../models/nivel.dart';
import '../services/ejercicio_service.dart';

class ExerciseFormScreen extends StatefulWidget {
  final Ejercicio? ejercicio;

  const ExerciseFormScreen({
    super.key,
    this.ejercicio,
  });

  @override
  State<ExerciseFormScreen> createState() =>
      _ExerciseFormScreenState();
}

class _ExerciseFormScreenState
    extends State<ExerciseFormScreen> {

  final Color verde = const Color(0xFF91E84A);
  final Color oscuro = const Color(0xFF001015);

  final _formKey = GlobalKey<FormState>();

  final EjercicioService _servicio = EjercicioService();

  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _duracionController = TextEditingController();

  List<Categoria> categorias = [];
  List<Nivel> niveles = [];

  int? categoriaSeleccionada;
  int? nivelSeleccionado;

  bool cargando = true;
  bool guardando = false;
  String? error;

  // Saber si estamos creando o editando
  bool get editando => widget.ejercicio != null;

  @override
  void initState() {
    super.initState();

    // Cargar los datos si se esta editando
    if (editando) {
      final ejercicio = widget.ejercicio!;

      _nombreController.text = ejercicio.nombre;
      _descripcionController.text = ejercicio.descripcion;
      _duracionController.text =
          ejercicio.duracionMinutos.toString();

      categoriaSeleccionada = ejercicio.categoriaId;
      nivelSeleccionado = ejercicio.nivelId;
    }

    cargarCatalogos();
  }

  // Consultar categorias y niveles desde Supabase
  Future<void> cargarCatalogos() async {
    setState(() {
      cargando = true;
      error = null;
    });

    try {
      final listaCategorias =
          await _servicio.obtenerCategorias();

      final listaNiveles =
          await _servicio.obtenerNiveles();

      if (!mounted) return;

      setState(() {
        categorias = listaCategorias;
        niveles = listaNiveles;

        if (!categorias.any(
          (c) => c.id == categoriaSeleccionada,
        )) {
          categoriaSeleccionada = null;
        }

        if (!niveles.any(
          (n) => n.id == nivelSeleccionado,
        )) {
          nivelSeleccionado = null;
        }

        cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = 'No se pudieron cargar los datos';
      });

      debugPrint('Error al cargar catalogos: $e');
    }
  }

  // Guardar o actualizar el ejercicio
  Future<void> guardarEjercicio() async {
    if (guardando) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      guardando = true;
    });

    try {
      final ejercicio = Ejercicio(
        id: widget.ejercicio?.id,
        nombre: _nombreController.text.trim(),
        descripcion: _descripcionController.text.trim(),
        categoriaId: categoriaSeleccionada!,
        nivelId: nivelSeleccionado!,
        duracionMinutos: int.parse(
          _duracionController.text.trim(),
        ),
        imagenUrl: widget.ejercicio?.imagenUrl,
      );

      if (editando) {
        await _servicio.actualizarEjercicio(ejercicio);
      } else {
        await _servicio.crearEjercicio(ejercicio);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green.shade700,
          content: Text(
            editando
                ? 'Ejercicio actualizado correctamente'
                : 'Ejercicio registrado correctamente',
          ),
        ),
      );

      Navigator.pop(context, true);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'No se pudo guardar el ejercicio',
          ),
        ),
      );

      debugPrint('Error al guardar ejercicio: $e');

    } finally {
      if (mounted) {
        setState(() {
          guardando = false;
        });
      }
    }
  }

  // Diseño de los campos
  InputDecoration decoracion({
    required String texto,
    required IconData icono,
  }) {
    return InputDecoration(
      labelText: texto,
      prefixIcon: Icon(
        icono,
        color: oscuro,
      ),
      filled: true,
      fillColor: const Color(0xFFF0F4F8),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: verde,
          width: 2,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _duracionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: oscuro,
        toolbarHeight: 80,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: guardando
              ? null
              : () => Navigator.pop(context),
        ),

        title: Text(
          editando
              ? 'Editar ejercicio'
              : 'Nuevo ejercicio',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: cargando
          ? Center(
              child: CircularProgressIndicator(
                color: verde,
              ),
            )

          : error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 60,
                        color: Colors.grey,
                      ),

                      const SizedBox(height: 15),

                      Text(error!),

                      const SizedBox(height: 20),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: verde,
                          foregroundColor: Colors.black,
                        ),
                        onPressed: cargarCatalogos,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )

              : SingleChildScrollView(
                  padding: const EdgeInsets.all(22),

                  child: Form(
                    key: _formKey,

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        // Encabezado del formulario
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(25),

                          decoration: BoxDecoration(
                            color: oscuro,
                            borderRadius:
                                BorderRadius.circular(22),
                          ),

                          child: Column(
                            children: [
                              Icon(
                                editando
                                    ? Icons.edit_note
                                    : Icons.sports_tennis,
                                color: verde,
                                size: 65,
                              ),

                              const SizedBox(height: 15),

                              Text(
                                editando
                                    ? 'Actualiza tu ejercicio'
                                    : 'Agrega un nuevo ejercicio',
                                textAlign: TextAlign.center,

                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 10),

                              const Text(
                                'Completa la información del ejercicio',
                                textAlign: TextAlign.center,

                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        const Text(
                          'Información del ejercicio',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Nombre
                        TextFormField(
                          controller: _nombreController,
                          enabled: !guardando,

                          decoration: decoracion(
                            texto: 'Nombre del ejercicio',
                            icono: Icons.sports_tennis,
                          ),

                          validator: (valor) {
                            if (valor == null ||
                                valor.trim().isEmpty) {
                              return 'Ingresa el nombre del ejercicio';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // Descripcion
                        TextFormField(
                          controller: _descripcionController,
                          enabled: !guardando,
                          maxLines: 4,

                          decoration: decoracion(
                            texto: 'Descripción',
                            icono: Icons.description_outlined,
                          ),

                          validator: (valor) {
                            if (valor == null ||
                                valor.trim().isEmpty) {
                              return 'Ingresa una descripción';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // Categoria
                        DropdownButtonFormField<int>(
                          initialValue: categoriaSeleccionada,
                          isExpanded: true,

                          decoration: decoracion(
                            texto: 'Categoría',
                            icono: Icons.category_outlined,
                          ),

                          items: categorias.map((categoria) {
                            return DropdownMenuItem<int>(
                              value: categoria.id,
                              child: Text(categoria.nombre),
                            );
                          }).toList(),

                          onChanged: guardando
                              ? null
                              : (valor) {
                                  setState(() {
                                    categoriaSeleccionada =
                                        valor;
                                  });
                                },

                          validator: (valor) {
                            if (valor == null) {
                              return 'Selecciona una categoría';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // Nivel
                        DropdownButtonFormField<int>(
                          initialValue: nivelSeleccionado,
                          isExpanded: true,

                          decoration: decoracion(
                            texto: 'Nivel de dificultad',
                            icono: Icons.bar_chart,
                          ),

                          items: niveles.map((nivel) {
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
                              return 'Selecciona un nivel';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // Duracion
                        TextFormField(
                          controller: _duracionController,
                          enabled: !guardando,
                          keyboardType: TextInputType.number,

                          decoration: decoracion(
                            texto: 'Duración en minutos',
                            icono: Icons.timer_outlined,
                          ),

                          validator: (valor) {
                            if (valor == null ||
                                valor.trim().isEmpty) {
                              return 'Ingresa la duración';
                            }

                            final minutos =
                                int.tryParse(valor.trim());

                            if (minutos == null ||
                                minutos <= 0) {
                              return 'Ingresa una duración válida';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 35),

                        // Boton para guardar
                        SizedBox(
                          width: double.infinity,
                          height: 58,

                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: verde,
                              foregroundColor: Colors.black,

                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                            ),

                            onPressed: guardando
                                ? null
                                : guardarEjercicio,

                            child: guardando
                                ? const SizedBox(
                                    width: 25,
                                    height: 25,

                                    child:
                                        CircularProgressIndicator(
                                      color: Colors.black,
                                      strokeWidth: 3,
                                    ),
                                  )

                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,

                                    children: [
                                      const Icon(Icons.save),

                                      const SizedBox(width: 10),

                                      Text(
                                        editando
                                            ? 'Guardar cambios'
                                            : 'Guardar ejercicio',

                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        // Boton cancelar
                        SizedBox(
                          width: double.infinity,
                          height: 55,

                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: oscuro,

                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(16),
                              ),
                            ),

                            onPressed: guardando
                                ? null
                                : () => Navigator.pop(context),

                            child: const Text(
                              'Cancelar',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                ),
    );
  }
}