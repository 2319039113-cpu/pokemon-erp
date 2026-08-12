class Proveedor {
  final int id;

  final String nombreEmpresa;
  final String? contacto;

  final String? telefono;
  final String? email;

  final String? direccion;
  final String? rfc;
  final String? notas;

  final bool activo;

  Proveedor({
    required this.id,
    required this.nombreEmpresa,
    this.contacto,
    this.telefono,
    this.email,
    this.direccion,
    this.rfc,
    this.notas,
    required this.activo,
  });

  factory Proveedor.fromMap(
    Map<String, dynamic> map,
  ) {
    return Proveedor(
      id: map['id'],
      nombreEmpresa:
          map['nombre_empresa'] ?? '',
      contacto:
          map['contacto'],
      telefono:
          map['telefono'],
      email:
          map['email'],
      direccion:
          map['direccion'],
      rfc:
          map['rfc'],
      notas:
          map['notas'],
      activo:
          map['activo'] ?? true,
    );
  }
}