class Producto {
  final int id;
  final String codigo;
  final String nombre;
  final String? descripcion;

  final int? categoriaId;
  final String? categoria;

  final double precioCompra;
  final double precioVenta;

  final int stock;
  final int stockMinimo;

  final String? imagenUrl;
  final bool activo;

  Producto({
    required this.id,
    required this.codigo,
    required this.nombre,
    this.descripcion,
    this.categoriaId,
    this.categoria,
    required this.precioCompra,
    required this.precioVenta,
    required this.stock,
    required this.stockMinimo,
    this.imagenUrl,
    required this.activo,
  });

  factory Producto.fromMap(
    Map<String, dynamic> map,
  ) {
    final categoriaData =
        map['categorias'];

    final inventarioData =
        map['inventario'];

    int stockActual = 0;

    if (inventarioData is List &&
        inventarioData.isNotEmpty) {
      stockActual =
          inventarioData.first['stock'] ?? 0;
    } else if (inventarioData is Map) {
      stockActual =
          inventarioData['stock'] ?? 0;
    }

    return Producto(
      id: map['id'],
      codigo: map['codigo'] ?? '',
      nombre: map['nombre'] ?? '',
      descripcion: map['descripcion'],
      categoriaId: map['categoria_id'],
      categoria:
          categoriaData?['nombre'],
      precioCompra:
          (map['precio_compra'] ?? 0)
              .toDouble(),
      precioVenta:
          (map['precio_venta'] ?? 0)
              .toDouble(),
      stock: stockActual,
      stockMinimo:
          map['stock_minimo'] ?? 0,
      imagenUrl: map['imagen_url'],
      activo: map['activo'] ?? true,
    );
  }

  bool get stockBajo {
    return stock <= stockMinimo;
  }
}