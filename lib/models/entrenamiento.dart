class Entrenamiento {
  final int? id;
  final String usuarioId;
  final int? rutinaId;
  final DateTime fechaInicio;
  final DateTime? fechaFin;
  final int? duracionMinutos;
  final String estado;
  final String? observaciones;

  Entrenamiento({
    this.id,
    required this.usuarioId,
    this.rutinaId,
    required this.fechaInicio,
    this.fechaFin,
    this.duracionMinutos,
    required this.estado,
    this.observaciones,
  });

  // Obtener los entrenamientos registrados
  factory Entrenamiento.fromJson(Map<String, dynamic> json) {
    return Entrenamiento(
      id: json['id'],
      usuarioId: json['usuario_id'],
      rutinaId: json['rutina_id'],
      fechaInicio: DateTime.parse(json['fecha_inicio']),
      fechaFin: json['fecha_fin'] != null
          ? DateTime.parse(json['fecha_fin'])
          : null,
      duracionMinutos: json['duracion_minutos'],
      estado: json['estado'],
      observaciones: json['observaciones'],
    );
  }

  // Guardar los datos del entrenamiento
  Map<String, dynamic> toJson() {
    return {
      'usuario_id': usuarioId,
      'rutina_id': rutinaId,
      'fecha_inicio': fechaInicio.toUtc().toIso8601String(),
      'fecha_fin': fechaFin?.toUtc().toIso8601String(),
      'duracion_minutos': duracionMinutos,
      'estado': estado,
      'observaciones': observaciones,
    };
  }
}