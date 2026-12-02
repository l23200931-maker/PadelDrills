class Rutina {
  final int? id;
  final String nombre;
  final String descripcion;
  final int nivelId;
  final int duracionMinutos;

  Rutina({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.nivelId,
    required this.duracionMinutos,
  });

  // Obtener una rutina desde Supabase
  factory Rutina.fromJson(Map<String, dynamic> json) {
    return Rutina(
      id: json['id'],
      nombre: json['nombre'],
      descripcion: json['descripcion'] ?? '',
      nivelId: json['nivel_id'],
      duracionMinutos: json['duracion_minutos'],
    );
  }

  // Datos para guardar una rutina
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'nivel_id': nivelId,
      'duracion_minutos': duracionMinutos,
    };
  }
}