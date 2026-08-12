import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/compra.dart';
import '../../services/compra_service.dart';

class DetalleCompraScreen extends StatefulWidget {
  final Compra compra;

  const DetalleCompraScreen({
    super.key,
    required this.compra,
  });

  @override
  State<DetalleCompraScreen> createState() =>
      _DetalleCompraScreenState();
}

class _DetalleCompraScreenState
    extends State<DetalleCompraScreen> {
  final CompraService _service =
      CompraService();

  List<Map<String, dynamic>> _detalles = [];

  bool _cargando = true;
  bool _recibiendo = false;

  @override
  void initState() {
    super.initState();

    _cargarDetalle();
  }

  Future<void> _cargarDetalle() async {
    try {
      final data =
          await _service.obtenerDetalleCompra(
        widget.compra.id,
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

      _mensaje(
        'Error cargando detalle: $e',
      );
    }
  }

  Future<void> _recibirCompra() async {
    final confirmar =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Recibir compra',
          ),
          content: const Text(
            '¿Confirmas que toda la mercancía de esta compra ya llegó? '
            'El inventario aumentará automáticamente.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'Cancelar',
              ),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              icon: const Icon(
                Icons.inventory,
              ),
              label: const Text(
                'Recibir',
              ),
            ),
          ],
        );
      },
    );

    if (confirmar != true) {
      return;
    }

    setState(() {
      _recibiendo = true;
    });

    try {
      await _service.recibirCompra(
        widget.compra.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Compra recibida e inventario actualizado.',
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      _mensaje(
        'No se pudo recibir la compra: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _recibiendo = false;
        });
      }
    }
  }

  void _mensaje(
    String mensaje,
  ) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(mensaje),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compra =
        widget.compra;

    final fecha = DateFormat(
      'dd/MM/yyyy HH:mm',
    ).format(
      compra.fecha.toLocal(),
    );

    final fechaRecepcion =
        compra.fechaRecepcion != null
            ? DateFormat(
                'dd/MM/yyyy HH:mm',
              ).format(
                compra.fechaRecepcion!
                    .toLocal(),
              )
            : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          compra.folio ??
              'Compra #${compra.id}',
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _cargarDetalle,
        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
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
                            Icons.shopping_cart,
                          ),
                        ),

                        const SizedBox(
                          width: 15,
                        ),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(
                                compra.folio ??
                                    'Compra #${compra.id}',
                                style:
                                    const TextStyle(
                                  fontSize: 21,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                              Text(
                                compra.proveedor ??
                                    'Sin proveedor',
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

                    if (fechaRecepcion !=
                        null)
                      Text(
                        'Recibida: $fechaRecepcion',
                      ),

                    const SizedBox(
                      height: 10,
                    ),

                    Row(
                      children: [
                        const Text(
                          'Estado: ',
                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        Chip(
                          avatar: Icon(
                            compra.estaPendiente
                                ? Icons.schedule
                                : compra.estaRecibida
                                    ? Icons.check
                                    : Icons.block,
                            size: 18,
                          ),
                          label: Text(
                            compra.estado
                                .toUpperCase(),
                          ),
                        ),
                      ],
                    ),

                    if (compra.notas != null &&
                        compra.notas!
                            .trim()
                            .isNotEmpty)
                      Padding(
                        padding:
                            const EdgeInsets.only(
                          top: 8,
                        ),
                        child: Text(
                          'Notas: ${compra.notas}',
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Productos de la compra',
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
                      'No existen productos en esta compra.',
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
                      compra.subtotal,
                    ),

                    _fila(
                      'Impuestos',
                      compra.impuestos,
                    ),

                    const Divider(),

                    _fila(
                      'TOTAL',
                      compra.total,
                      grande: true,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            if (compra.estaPendiente)
              SizedBox(
                height: 55,
                child:
                    FilledButton.icon(
                  onPressed:
                      _recibiendo
                          ? null
                          : _recibirCompra,
                  icon: const Icon(
                    Icons.inventory,
                  ),
                  label: Text(
                    _recibiendo
                        ? 'RECIBIENDO...'
                        : 'RECIBIR MERCANCÍA',
                  ),
                ),
              ),

            if (compra.estaRecibida)
              const Card(
                child: Padding(
                  padding:
                      EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Esta compra ya fue recibida y su mercancía fue agregada al inventario.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (compra.estaCancelada)
              const Card(
                child: Padding(
                  padding:
                      EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.block,
                        color: Colors.red,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Esta compra está cancelada.',
                        ),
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

    final subtotal =
        _toDouble(
      detalle['subtotal'],
    );

    final imagen =
        producto?['imagen_url']
            ?.toString();

    return Card(
      margin:
          const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: _imagenProducto(
          imagen,
        ),

        title: Text(
          producto?['nombre'] ??
              'Producto',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              producto?['codigo'] ?? '',
            ),
            Text(
              '$cantidad × \$${precio.toStringAsFixed(2)}',
            ),
          ],
        ),

        trailing: Text(
          '\$${subtotal.toStringAsFixed(2)}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _imagenProducto(
    String? url,
  ) {
    if (url == null ||
        url.trim().isEmpty) {
      return const CircleAvatar(
        child: Icon(
          Icons.inventory_2,
        ),
      );
    }

    return ClipRRect(
      borderRadius:
          BorderRadius.circular(10),
      child: Image.network(
        url,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        errorBuilder: (
          context,
          error,
          stackTrace,
        ) {
          return const CircleAvatar(
            child: Icon(
              Icons.inventory_2,
            ),
          );
        },
      ),
    );
  }

  Widget _fila(
    String nombre,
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
            nombre,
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
            '\$${valor.toStringAsFixed(2)}',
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
}