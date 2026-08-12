class MovimientoInventario {
  final int id;

  final int productoId;

  final String tipo;

  final int cantidad;

  final int stockAnterior;
  final int stockNuevo;

  final String? motivo;

  final DateTime fecha;

  MovimientoInventario({
    required this.id,
    required this.productoId,
    required this.tipo,
    required this.cantidad,
    required this.stockAnterior,
    required this.stockNuevo,
    this.motivo,
    required this.fecha,
  });

  factory MovimientoInventario.fromMap(
    Map<String, dynamic> map,
  ) {
    return MovimientoInventario(
      id: map['id'],
      productoId: map['producto_id'],
      tipo: map['tipo'],
      cantidad: map['cantidad'],
      stockAnterior:
          map['stock_anterior'],
      stockNuevo:
          map['stock_nuevo'],
      motivo: map['motivo'],
      fecha:
          DateTime.parse(map['creado_en']),
    );
  }
}