class Nivel {
  final int id;
  final String nombre;

  Nivel({
    required this.id,
    required this.nombre,
  });

  // Obtener el nivel desde Supabase
  factory Nivel.fromJson(Map<String, dynamic> json) {
    return Nivel(
      id: json['id'],
      nombre: json['nombre'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
    };
  }
}