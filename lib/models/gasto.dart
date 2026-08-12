class Gasto {
  final int id;

  final String concepto;
  final String? descripcion;

  final double monto;

  final DateTime fecha;

  final String? categoria;
  final String metodoPago;

  final String? referencia;

  final bool activo;

  Gasto({
    required this.id,
    required this.concepto,
    this.descripcion,
    required this.monto,
    required this.fecha,
    this.categoria,
    required this.metodoPago,
    this.referencia,
    required this.activo,
  });

  factory Gasto.fromMap(
    Map<String, dynamic> map,
  ) {
    return Gasto(
      id: map['id'],
      concepto:
          map['concepto'] ?? '',
      descripcion:
          map['descripcion'],
      monto:
          _toDouble(map['monto']),
      fecha:
          DateTime.parse(
        map['fecha'].toString(),
      ),
      categoria:
          map['categoria'],
      metodoPago:
          map['metodo_pago'] ??
              'efectivo',
      referencia:
          map['referencia'],
      activo:
          map['activo'] ?? true,
    );
  }

  static double _toDouble(
    dynamic value,
  ) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value?.toString() ?? '0',
        ) ??
        0;
  }
}