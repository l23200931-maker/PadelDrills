class Usuario {
  final String id;
  final String nombre;
  final String apellidos;
  final int nivelId;
  final String? fotoUrl;
  final DateTime? fechaRegistro;

  Usuario({
    required this.id,
    required this.nombre,
    required this.apellidos,
    required this.nivelId,
    this.fotoUrl,
    this.fechaRegistro,
  });

  // Obtener los datos del perfil
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      nombre: json['nombre'],
      apellidos: json['apellidos'] ?? '',
      nivelId: json['nivel_id'],
      fotoUrl: json['foto_url'],
      fechaRegistro: json['fecha_registro'] != null
          ? DateTime.parse(json['fecha_registro'])
          : null,
    );
  }

  // Actualizar los datos del usuario
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'apellidos': apellidos,
      'nivel_id': nivelId,
      'foto_url': fotoUrl,
    };
  }

  // Obtener el nombre completo
  String get nombreCompleto {
    return '$nombre $apellidos'.trim();
  }
}