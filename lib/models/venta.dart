class Venta {
  final int id;

  final String? folio;

  final int? clienteId;
  final String? cliente;

  final DateTime fecha;

  final double subtotal;
  final double impuestos;
  final double descuento;
  final double total;

  final String metodoPago;
  final String estado;

  final String? notas;

  Venta({
    required this.id,
    this.folio,
    this.clienteId,
    this.cliente,
    required this.fecha,
    required this.subtotal,
    required this.impuestos,
    required this.descuento,
    required this.total,
    required this.metodoPago,
    required this.estado,
    this.notas,
  });

  factory Venta.fromMap(
    Map<String, dynamic> map,
  ) {
    final clienteData =
        map['clientes'];

    return Venta(
      id: map['id'],
      folio: map['folio'],
      clienteId: map['cliente_id'],
      cliente: clienteData != null
          ? '${clienteData['nombre'] ?? ''} ${clienteData['apellido'] ?? ''}'
              .trim()
          : null,
      fecha: DateTime.parse(
        map['fecha'].toString(),
      ),
      subtotal:
          _toDouble(map['subtotal']),
      impuestos:
          _toDouble(map['impuestos']),
      descuento:
          _toDouble(map['descuento']),
      total:
          _toDouble(map['total']),
      metodoPago:
          map['metodo_pago'] ??
              'efectivo',
      estado:
          map['estado'] ??
              'completada',
      notas:
          map['notas'],
    );
  }

  static double _toDouble(
    dynamic value,
  ) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0;
  }
}