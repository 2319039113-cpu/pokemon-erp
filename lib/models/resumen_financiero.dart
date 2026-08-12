class ResumenFinanciero {
  final double ingresos;
  final double compras;
  final double gastos;
  final double egresos;
  final double utilidad;

  final int ventasCount;
  final int comprasCount;
  final int gastosCount;

  ResumenFinanciero({
    required this.ingresos,
    required this.compras,
    required this.gastos,
    required this.egresos,
    required this.utilidad,
    required this.ventasCount,
    required this.comprasCount,
    required this.gastosCount,
  });

  factory ResumenFinanciero.fromMap(
    Map<String, dynamic> map,
  ) {
    return ResumenFinanciero(
      ingresos:
          _toDouble(map['ingresos']),
      compras:
          _toDouble(map['compras']),
      gastos:
          _toDouble(map['gastos']),
      egresos:
          _toDouble(map['egresos']),
      utilidad:
          _toDouble(map['utilidad']),
      ventasCount:
          _toInt(map['ventas_count']),
      comprasCount:
          _toInt(map['compras_count']),
      gastosCount:
          _toInt(map['gastos_count']),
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