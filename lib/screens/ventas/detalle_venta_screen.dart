import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/venta.dart';
import '../../services/venta_service.dart';

class DetalleVentaScreen extends StatefulWidget {
  final Venta venta;

  const DetalleVentaScreen({
    super.key,
    required this.venta,
  });

  @override
  State<DetalleVentaScreen> createState() =>
      _DetalleVentaScreenState();
}

class _DetalleVentaScreenState
    extends State<DetalleVentaScreen> {
  final VentaService _service =
      VentaService();

  List<Map<String, dynamic>> _detalles = [];

  bool _cargando = true;

  @override
  void initState() {
    super.initState();

    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data =
          await _service.obtenerDetalleVenta(
        widget.venta.id,
      );

      if (!mounted) return;

      setState(() {
        _detalles = data;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error cargando detalle: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final venta =
        widget.venta;

    final fecha = DateFormat(
      'dd/MM/yyyy HH:mm',
    ).format(
      venta.fecha.toLocal(),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          venta.folio ??
              'Venta #${venta.id}',
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _cargar,

        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),

          padding:
              const EdgeInsets.all(20),

          children: [
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          child: Icon(
                            Icons.receipt_long,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [
                              Text(
                                venta.folio ??
                                    'Venta #${venta.id}',
                                style:
                                    const TextStyle(
                                  fontSize: 21,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),

                              Text(
                                venta.cliente ??
                                    'Público general',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const Divider(
                      height: 30,
                    ),

                    Text(
                      'Fecha: $fecha',
                    ),

                    Text(
                      'Método de pago: ${_nombreMetodoPago(venta.metodoPago)}',
                    ),

                    const SizedBox(height: 8),

                    Chip(
                      label: Text(
                        venta.estado
                            .toUpperCase(),
                      ),
                    ),

                    if (venta.notas != null &&
                        venta.notas!
                            .trim()
                            .isNotEmpty)
                      Text(
                        'Notas: ${venta.notas}',
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Productos',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (_cargando)
              const Padding(
                padding:
                    EdgeInsets.all(40),
                child: Center(
                  child:
                      CircularProgressIndicator(),
                ),
              )
            else if (_detalles.isEmpty)
              const Card(
                child: Padding(
                  padding:
                      EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      'No hay productos registrados.',
                    ),
                  ),
                ),
              )
            else
              ..._detalles.map(
                _detalleCard,
              ),

            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(20),

                child: Column(
                  children: [
                    _fila(
                      'Subtotal',
                      venta.subtotal,
                    ),

                    _fila(
                      'Impuestos',
                      venta.impuestos,
                    ),

                    _fila(
                      'Descuento',
                      -venta.descuento,
                    ),

                    const Divider(),

                    _fila(
                      'TOTAL',
                      venta.total,
                      grande: true,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _detalleCard(
    Map<String, dynamic> detalle,
  ) {
    final producto =
        detalle['productos'];

    final cantidad =
        detalle['cantidad'] ?? 0;

    final precio =
        _toDouble(
      detalle['precio_unitario'],
    );

    final descuento =
        _toDouble(
      detalle['descuento'],
    );

    final subtotal =
        _toDouble(
      detalle['subtotal'],
    );

    return Card(
      margin:
          const EdgeInsets.only(
        bottom: 10,
      ),

      child: ListTile(
        leading:
            const CircleAvatar(
          child:
              Icon(Icons.catching_pokemon),
        ),

        title: Text(
          producto?['nombre'] ??
              'Producto',
          style:
              const TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              producto?['codigo'] ??
                  '',
            ),

            Text(
              '$cantidad × \$${precio.toStringAsFixed(2)}',
            ),

            if (descuento > 0)
              Text(
                'Descuento: \$${descuento.toStringAsFixed(2)}',
              ),
          ],
        ),

        trailing: Text(
          '\$${subtotal.toStringAsFixed(2)}',
          style:
              const TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _fila(
    String titulo,
    double valor, {
    bool grande = false,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 6,
      ),

      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,

        children: [
          Text(
            titulo,
            style: TextStyle(
              fontSize:
                  grande ? 18 : 15,
              fontWeight:
                  grande
                      ? FontWeight.bold
                      : FontWeight.normal,
            ),
          ),

          Text(
            valor < 0
                ? '-\$${valor.abs().toStringAsFixed(2)}'
                : '\$${valor.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize:
                  grande ? 20 : 15,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  double _toDouble(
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

  String _nombreMetodoPago(
    String metodo,
  ) {
    switch (metodo) {
      case 'efectivo':
        return 'Efectivo';

      case 'tarjeta':
        return 'Tarjeta';

      case 'transferencia':
        return 'Transferencia';

      default:
        return 'Otro';
    }
  }
}