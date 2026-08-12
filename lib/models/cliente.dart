class Cliente {
  final int id;

  final String nombre;
  final String? apellido;

  final String? telefono;
  final String? email;

  final String? direccion;

  final bool activo;

  Cliente({
    required this.id,
    required this.nombre,
    this.apellido,
    this.telefono,
    this.email,
    this.direccion,
    required this.activo,
  });

  factory Cliente.fromMap(
    Map<String, dynamic> map,
  ) {
    return Cliente(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      apellido: map['apellido'],
      telefono: map['telefono'],
      email: map['email'],
      direccion: map['direccion'],
      activo: map['activo'] ?? true,
    );
  }

  String get nombreCompleto {
    return '$nombre ${apellido ?? ''}'
        .trim();
  }
}