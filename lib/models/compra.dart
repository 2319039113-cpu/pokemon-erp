class Compra {
  final int id;
  final String? folio;

  final int? proveedorId;
  final String? proveedor;

  final DateTime fecha;
  final DateTime? fechaRecepcion;

  final double subtotal;
  final double impuestos;
  final double total;

  final String estado;
  final String? notas;

  Compra({
    required this.id,
    this.folio,
    this.proveedorId,
    this.proveedor,
    required this.fecha,
    this.fechaRecepcion,
    required this.subtotal,
    required this.impuestos,
    required this.total,
    required this.estado,
    this.notas,
  });

  factory Compra.fromMap(
    Map<String, dynamic> map,
  ) {
    final proveedorData = map['proveedores'];

    return Compra(
      id: map['id'],
      folio: map['folio'],
      proveedorId: map['proveedor_id'],
      proveedor:
          proveedorData?['nombre_empresa'],
      fecha: DateTime.parse(
        map['fecha'].toString(),
      ),
      fechaRecepcion:
          map['fecha_recepcion'] != null
              ? DateTime.parse(
                  map['fecha_recepcion']
                      .toString(),
                )
              : null,
      subtotal:
          _toDouble(map['subtotal']),
      impuestos:
          _toDouble(map['impuestos']),
      total:
          _toDouble(map['total']),
      estado:
          map['estado']?.toString() ??
              'pendiente',
      notas:
          map['notas']?.toString(),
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

  bool get estaPendiente {
    return estado == 'pendiente';
  }

  bool get estaRecibida {
    return estado == 'recibida';
  }

  bool get estaCancelada {
    return estado == 'cancelada';
  }
}