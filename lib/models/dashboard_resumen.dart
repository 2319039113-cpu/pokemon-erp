class DashboardResumen {
  final double ventasHoy;
  final double ventasMes;

  final double comprasMes;
  final double gastosMes;

  final double utilidadMes;

  final int comprasPendientes;

  final int productos;
  final int stockBajo;
  final int clientes;

  DashboardResumen({
    required this.ventasHoy,
    required this.ventasMes,
    required this.comprasMes,
    required this.gastosMes,
    required this.utilidadMes,
    required this.comprasPendientes,
    required this.productos,
    required this.stockBajo,
    required this.clientes,
  });

  factory DashboardResumen.fromMap(
    Map<String, dynamic> map,
  ) {
    return DashboardResumen(
      ventasHoy:
          _toDouble(map['ventas_hoy']),

      ventasMes:
          _toDouble(map['ventas_mes']),

      comprasMes:
          _toDouble(map['compras_mes']),

      gastosMes:
          _toDouble(map['gastos_mes']),

      utilidadMes:
          _toDouble(map['utilidad_mes']),

      comprasPendientes:
          _toInt(
        map['compras_pendientes'],
      ),

      productos:
          _toInt(map['productos']),

      stockBajo:
          _toInt(map['stock_bajo']),

      clientes:
          _toInt(map['clientes']),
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

  static int _toInt(
    dynamic value,
  ) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
          value?.toString() ?? '0',
        ) ??
        0;
  }
}