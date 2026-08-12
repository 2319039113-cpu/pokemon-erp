import 'package:flutter/material.dart';

import '../../models/cliente.dart';
import '../../models/item_venta.dart';
import '../../models/producto.dart';

import '../../services/venta_service.dart';

class NuevaVentaScreen extends StatefulWidget {
  const NuevaVentaScreen({
    super.key,
  });

  @override
  State<NuevaVentaScreen> createState() =>
      _NuevaVentaScreenState();
}

class _NuevaVentaScreenState
    extends State<NuevaVentaScreen> {
  final VentaService _service =
      VentaService();

  List<Cliente> _clientes = [];
  List<Producto> _productos = [];

  final List<ItemVenta> _items = [];

  int? _clienteId;

  String _metodoPago = 'efectivo';

  final TextEditingController _descuento =
      TextEditingController(
    text: '0',
  );

  final TextEditingController _impuestos =
      TextEditingController(
    text: '0',
  );

  final TextEditingController _notas =
      TextEditingController();

  bool _cargando = true;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();

    _cargar();
  }

  @override
  void dispose() {
    _descuento.dispose();
    _impuestos.dispose();
    _notas.dispose();

    super.dispose();
  }

  Future<void> _cargar() async {
    try {
      final clientesData =
          await _service
              .obtenerClientesActivos();

      final productosData =
          await _service
              .obtenerProductos();

      if (!mounted) return;

      setState(() {
        _clientes = clientesData
            .map(
              (item) =>
                  Cliente.fromMap(item),
            )
            .toList();

        _productos = productosData
            .map(
              (item) =>
                  Producto.fromMap(item),
            )
            .where(
              (producto) =>
                  producto.stock > 0,
            )
            .toList();

        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      _mensaje(
        'Error cargando datos: $e',
      );
    }
  }

  double get _subtotal {
    return _items.fold<double>(
      0,
      (
        total,
        item,
      ) =>
          total + item.subtotal,
    );
  }

  double get _descuentoGeneral {
    return double.tryParse(
          _descuento.text.trim(),
        ) ??
        0;
  }

  double get _impuestosValor {
    return double.tryParse(
          _impuestos.text.trim(),
        ) ??
        0;
  }

  double get _total {
    final total =
        _subtotal +
        _impuestosValor -
        _descuentoGeneral;

    return total < 0
        ? 0
        : total;
  }

  Future<void> _agregarProducto() async {
    Producto? producto;

    final cantidad =
        TextEditingController(
      text: '1',
    );

    final precio =
        TextEditingController();

    final descuento =
        TextEditingController(
      text: '0',
    );

    final guardar =
        await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
            dialogContext,
            setDialogState,
          ) {
            return AlertDialog(
              title: const Text(
                'Agregar producto',
              ),

              content:
                  SingleChildScrollView(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,

                  children: [
                    DropdownButtonFormField<
                        Producto>(
                      isExpanded: true,

                      decoration:
                          const InputDecoration(
                        labelText:
                            'Producto',
                        border:
                            OutlineInputBorder(),
                      ),

                      items:
                          _productos.map(
                        (productoItem) {
                          return DropdownMenuItem<
                              Producto>(
                            value:
                                productoItem,

                            child: Text(
                              '${productoItem.codigo} - ${productoItem.nombre}',
                              overflow:
                                  TextOverflow
                                      .ellipsis,
                            ),
                          );
                        },
                      ).toList(),

                      onChanged: (value) {
                        producto = value;

                        if (value != null) {
                          precio.text =
                              value.precioVenta
                                  .toStringAsFixed(
                            2,
                          );

                          setDialogState(
                            () {},
                          );
                        }
                      },
                    ),

                    const SizedBox(
                      height: 15,
                    ),

                    if (producto != null)
                      Card(
                        child: Padding(
                          padding:
                              const EdgeInsets
                                  .all(
                            12,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.inventory_2,
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              Text(
                                'Stock disponible: ${producto!.stock}',
                              ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(
                      height: 15,
                    ),

                    TextField(
                      controller: cantidad,
                      keyboardType:
                          TextInputType.number,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Cantidad',
                        border:
                            OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(
                      height: 15,
                    ),

                    TextField(
                      controller: precio,
                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal: true,
                      ),
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Precio unitario',
                        prefixText:
                            '\$ ',
                        border:
                            OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(
                      height: 15,
                    ),

                    TextField(
                      controller:
                          descuento,
                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal: true,
                      ),
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Descuento del producto',
                        prefixText:
                            '\$ ',
                        border:
                            OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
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

                FilledButton(
                  onPressed: () {
                    if (producto == null) {
                      return;
                    }

                    final cant =
                        int.tryParse(
                      cantidad.text,
                    );

                    final precioVenta =
                        double.tryParse(
                      precio.text,
                    );

                    final descuentoItem =
                        double.tryParse(
                              descuento.text,
                            ) ??
                            0;

                    if (cant == null ||
                        cant <= 0) {
                      return;
                    }

                    if (cant >
                        producto!.stock) {
                      ScaffoldMessenger.of(
                        dialogContext,
                      ).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'No hay suficiente stock.',
                          ),
                        ),
                      );

                      return;
                    }

                    if (precioVenta ==
                            null ||
                        precioVenta < 0 ||
                        descuentoItem <
                            0) {
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      true,
                    );
                  },

                  child: const Text(
                    'Agregar',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (guardar != true ||
        producto == null) {
      cantidad.dispose();
      precio.dispose();
      descuento.dispose();

      return;
    }

    final cant =
        int.parse(
      cantidad.text,
    );

    final precioVenta =
        double.parse(
      precio.text,
    );

    final descuentoItem =
        double.tryParse(
              descuento.text,
            ) ??
            0;

    cantidad.dispose();
    precio.dispose();
    descuento.dispose();

    setState(() {
      final index =
          _items.indexWhere(
        (item) =>
            item.producto.id ==
            producto!.id,
      );

      if (index >= 0) {
        final nuevaCantidad =
            _items[index].cantidad +
            cant;

        if (nuevaCantidad >
            producto!.stock) {
          _mensaje(
            'No puedes agregar más unidades que el stock disponible.',
          );

          return;
        }

        _items[index].cantidad =
            nuevaCantidad;

        _items[index]
                .precioUnitario =
            precioVenta;

        _items[index].descuento =
            descuentoItem;
      } else {
        _items.add(
          ItemVenta(
            producto: producto!,
            cantidad: cant,
            precioUnitario:
                precioVenta,
            descuento:
                descuentoItem,
          ),
        );
      }
    });
  }

  void _eliminarItem(
    int index,
  ) {
    setState(() {
      _items.removeAt(index);
    });
  }

  Future<void> _registrarVenta() async {
    if (_items.isEmpty) {
      _mensaje(
        'Agrega productos a la venta.',
      );

      return;
    }

    if (_descuentoGeneral < 0) {
      _mensaje(
        'El descuento no puede ser negativo.',
      );

      return;
    }

    if (_impuestosValor < 0) {
      _mensaje(
        'Los impuestos no pueden ser negativos.',
      );

      return;
    }

    if (_total < 0) {
      _mensaje(
        'El total no puede ser negativo.',
      );

      return;
    }

    final confirmar =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Confirmar venta',
          ),
          content: Text(
            'Total a cobrar: \$${_total.toStringAsFixed(2)}',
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
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                'Cobrar',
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
      _guardando = true;
    });

    try {
      final ventaId =
          await _service
              .registrarVenta(
        clienteId:
            _clienteId,
        items:
            _items,
        descuento:
            _descuentoGeneral,
        impuestos:
            _impuestosValor,
        metodoPago:
            _metodoPago,
        notas:
            _notas.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Venta #$ventaId registrada correctamente.',
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      _mensaje(
        'No se pudo registrar la venta: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  void _mensaje(
    String mensaje,
  ) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nueva venta',
        ),
      ),

      body: ListView(
        padding:
            const EdgeInsets.all(20),

        children: [
          DropdownButtonFormField<int?>(
            initialValue: _clienteId,

            isExpanded: true,

            decoration:
                const InputDecoration(
              labelText:
                  'Cliente',
              prefixIcon:
                  Icon(Icons.person),
              border:
                  OutlineInputBorder(),
            ),

            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text(
                  'Público general',
                ),
              ),

              ..._clientes.map(
                (cliente) {
                  return DropdownMenuItem<
                      int?>(
                    value: cliente.id,
                    child: Text(
                      cliente.nombreCompleto,
                    ),
                  );
                },
              ),
            ],

            onChanged: (value) {
              setState(() {
                _clienteId = value;
              });
            },
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,

            children: [
              const Text(
                'Carrito',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              FilledButton.icon(
                onPressed:
                    _agregarProducto,
                icon:
                    const Icon(Icons.add),
                label:
                    const Text(
                  'Producto',
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          if (_items.isEmpty)
            const Card(
              child: Padding(
                padding:
                    EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    'Agrega productos a la venta.',
                  ),
                ),
              ),
            )
          else
            ..._items
                .asMap()
                .entries
                .map(
              (entry) {
                final index =
                    entry.key;

                final item =
                    entry.value;

                return Card(
                  child: ListTile(
                    leading:
                        const CircleAvatar(
                      child: Icon(
                        Icons.shopping_cart,
                      ),
                    ),

                    title: Text(
                      item.producto.nombre,
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          '${item.cantidad} × \$${item.precioUnitario.toStringAsFixed(2)}',
                        ),

                        if (item.descuento >
                            0)
                          Text(
                            'Descuento: \$${item.descuento.toStringAsFixed(2)}',
                          ),

                        Text(
                          'Stock: ${item.producto.stock}',
                        ),
                      ],
                    ),

                    trailing: Row(
                      mainAxisSize:
                          MainAxisSize.min,

                      children: [
                        Text(
                          '\$${item.subtotal.toStringAsFixed(2)}',
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        IconButton(
                          onPressed: () {
                            _eliminarItem(
                              index,
                            );
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 20),

          DropdownButtonFormField<String>(
            initialValue:
                _metodoPago,

            decoration:
                const InputDecoration(
              labelText:
                  'Método de pago',
              prefixIcon:
                  Icon(Icons.payment),
              border:
                  OutlineInputBorder(),
            ),

            items: const [
              DropdownMenuItem(
                value: 'efectivo',
                child:
                    Text('Efectivo'),
              ),
              DropdownMenuItem(
                value: 'tarjeta',
                child:
                    Text('Tarjeta'),
              ),
              DropdownMenuItem(
                value:
                    'transferencia',
                child:
                    Text('Transferencia'),
              ),
              DropdownMenuItem(
                value: 'otro',
                child:
                    Text('Otro'),
              ),
            ],

            onChanged: (value) {
              if (value == null) return;

              setState(() {
                _metodoPago = value;
              });
            },
          ),

          const SizedBox(height: 15),

          TextField(
            controller: _descuento,
            keyboardType:
                const TextInputType
                    .numberWithOptions(
              decimal: true,
            ),
            onChanged: (_) {
              setState(() {});
            },
            decoration:
                const InputDecoration(
              labelText:
                  'Descuento general',
              prefixText: '\$ ',
              prefixIcon:
                  Icon(Icons.discount),
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: _impuestos,
            keyboardType:
                const TextInputType
                    .numberWithOptions(
              decimal: true,
            ),
            onChanged: (_) {
              setState(() {});
            },
            decoration:
                const InputDecoration(
              labelText:
                  'Impuestos',
              prefixText: '\$ ',
              prefixIcon:
                  Icon(Icons.receipt),
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: _notas,
            maxLines: 3,
            decoration:
                const InputDecoration(
              labelText:
                  'Notas',
              prefixIcon:
                  Icon(Icons.notes),
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 25),

          Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(20),

              child: Column(
                children: [
                  _filaTotal(
                    'Subtotal',
                    _subtotal,
                  ),

                  _filaTotal(
                    'Impuestos',
                    _impuestosValor,
                  ),

                  _filaTotal(
                    'Descuento',
                    -_descuentoGeneral,
                  ),

                  const Divider(),

                  _filaTotal(
                    'TOTAL',
                    _total,
                    grande: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 58,
            child:
                FilledButton.icon(
              onPressed:
                  _guardando
                      ? null
                      : _registrarVenta,

              icon:
                  const Icon(
                Icons.point_of_sale,
              ),

              label: Text(
                _guardando
                    ? 'PROCESANDO...'
                    : 'COBRAR \$${_total.toStringAsFixed(2)}',
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _filaTotal(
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
                  grande ? 21 : 15,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}