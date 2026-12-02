class Ejercicio {
  final int? id;
  final String nombre;
  final String descripcion;
  final int categoriaId;
  final int nivelId;
  final int duracionMinutos;
  final String? imagenUrl;
  final DateTime? fechaCreacion;

  Ejercicio({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.categoriaId,
    required this.nivelId,
    required this.duracionMinutos,
    this.imagenUrl,
    this.fechaCreacion,
  });

  // Obtener los datos del ejercicio desde Supabase
  factory Ejercicio.fromJson(Map<String, dynamic> json) {
    return Ejercicio(
      id: json['id'],
      nombre: json['nombre'],
      descripcion: json['descripcion'] ?? '',
      categoriaId: json['categoria_id'],
      nivelId: json['nivel_id'],
      duracionMinutos: json['duracion_minutos'],
      imagenUrl: json['imagen_url'],
      fechaCreacion: json['fecha_creacion'] != null
          ? DateTime.parse(json['fecha_creacion'])
          : null,
    );
  }

  // Preparar los datos para guardar o editar un ejercicio
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria_id': categoriaId,
      'nivel_id': nivelId,
      'duracion_minutos': duracionMinutos,
      'imagen_url': imagenUrl,
    };
  }
}