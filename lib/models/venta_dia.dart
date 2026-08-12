class VentaDia {
  final DateTime fecha;
  final double total;

  VentaDia({
    required this.fecha,
    required this.total,
  });

  factory VentaDia.fromMap(
    Map<String, dynamic> map,
  ) {
    return VentaDia(
      fecha: DateTime.parse(
        map['fecha'].toString(),
      ),
      total: _toDouble(
        map['total'],
      ),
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