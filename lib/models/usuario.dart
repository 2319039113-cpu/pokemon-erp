class Usuario {
  final String id;

  final String? nombre;
  final String? apellido;
  final String? telefono;

  final bool activo;

  final int? rolId;
  final String? rol;
  final String? descripcionRol;

  Usuario({
    required this.id,
    this.nombre,
    this.apellido,
    this.telefono,
    required this.activo,
    this.rolId,
    this.rol,
    this.descripcionRol,
  });

  factory Usuario.fromMap(
    Map<String, dynamic> map,
  ) {

    final roles = map['roles'];

    return Usuario(
      id: map['id'],

      nombre: map['nombre'],

      apellido: map['apellido'],

      telefono: map['telefono'],

      activo: map['activo'] ?? true,

      rolId: map['rol_id'],

      rol: roles?['nombre'],

      descripcionRol:
          roles?['descripcion'],
    );
  }

  String get nombreCompleto {

    final n = nombre ?? '';
    final a = apellido ?? '';

    return '$n $a'.trim();
  }

  String get nombreRol {

    switch (rol) {

      case 'admin':
        return 'Administrador';

      case 'inventario':
        return 'Inventario';

      case 'compras_finanzas':
        return 'Compras y Finanzas';

      case 'ventas':
        return 'Ventas';

      default:
        return 'Sin rol';
    }
  }
}