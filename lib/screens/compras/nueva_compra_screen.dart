import 'package:flutter/material.dart';

import '../../models/item_compra.dart';
import '../../models/producto.dart';
import '../../models/proveedor.dart';

import '../../services/compra_service.dart';

class NuevaCompraScreen
    extends StatefulWidget {

  const NuevaCompraScreen({
    super.key,
  });

  @override
  State<NuevaCompraScreen>
      createState() =>
          _NuevaCompraScreenState();
}

class _NuevaCompraScreenState
    extends State<NuevaCompraScreen> {

  final CompraService _service =
      CompraService();

  List<Proveedor> _proveedores = [];
  List<Producto> _productos = [];

  final List<ItemCompra> _items = [];

  int? _proveedorId;

  final _impuestos =
      TextEditingController(
    text: '0',
  );

  final _notas =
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
    _impuestos.dispose();
    _notas.dispose();

    super.dispose();
  }

  Future<void> _cargar() async {

    try {

      final proveedoresData =
          await _service
              .obtenerProveedoresActivos();

      final productosData =
          await _service
              .obtenerProductos();

      if (!mounted) return;

      setState(() {

        _proveedores =
            proveedoresData
                .map(
                  (item) =>
                      Proveedor.fromMap(
                    item,
                  ),
                )
                .toList();

        _productos =
            productosData
                .map(
                  (item) =>
                      Producto.fromMap(
                    item,
                  ),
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

    return _items.fold(
      0,
      (
        total,
        item,
      ) =>
          total +
          item.subtotal,
    );
  }

  double get _impuesto {

    return double.tryParse(
          _impuestos.text,
        ) ??
        0;
  }

  double get _total =>
      _subtotal +
      _impuesto;

  Future<void>
      _agregarProducto() async {

    Producto? producto;

    final cantidad =
        TextEditingController(
      text: '1',
    );

    final precio =
        TextEditingController();

    final guardar =
        await showDialog<bool>(

      context: context,

      builder: (
        context,
      ) {

        return StatefulBuilder(

          builder: (
            context,
            setDialogState,
          ) {

            return AlertDialog(

              title:
                  const Text(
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

                      isExpanded:
                          true,

                      decoration:
                          const InputDecoration(
                        labelText:
                            'Producto',
                        border:
                            OutlineInputBorder(),
                      ),

                      items:
                          _productos
                              .map(
                        (
                          p,
                        ) {

                          return DropdownMenuItem<
                              Producto>(

                            value:
                                p,

                            child:
                                Text(
                              '${p.codigo} - ${p.nombre}',
                              overflow:
                                  TextOverflow.ellipsis,
                            ),
                          );
                        },
                      ).toList(),

                      onChanged:
                          (
                        value,
                      ) {

                        producto =
                            value;

                        if (value !=
                            null) {

                          precio.text =
                              value
                                  .precioCompra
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

                    TextField(
                      controller:
                          cantidad,

                      keyboardType:
                          TextInputType
                              .number,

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
                      controller:
                          precio,

                      keyboardType:
                          const TextInputType
                              .numberWithOptions(
                        decimal:
                            true,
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
                  ],
                ),
              ),

              actions: [

                TextButton(
                  onPressed:
                      () {

                    Navigator.pop(
                      context,
                      false,
                    );
                  },

                  child:
                      const Text(
                    'Cancelar',
                  ),
                ),

                FilledButton(
                  onPressed:
                      () {

                    if (producto ==
                        null) {

                      return;
                    }

                    final cant =
                        int.tryParse(
                      cantidad.text,
                    );

                    final precioValor =
                        double.tryParse(
                      precio.text,
                    );

                    if (cant ==
                            null ||
                        cant <= 0 ||
                        precioValor ==
                            null ||
                        precioValor <
                            0) {

                      return;
                    }

                    Navigator.pop(
                      context,
                      true,
                    );
                  },

                  child:
                      const Text(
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

      return;
    }

    final cant =
        int.parse(
      cantidad.text,
    );

    final precioValor =
        double.parse(
      precio.text,
    );

    cantidad.dispose();
    precio.dispose();

    setState(() {

      final index =
          _items.indexWhere(
        (item) =>
            item.producto.id ==
            producto!.id,
      );

      if (index >= 0) {

        _items[index]
            .cantidad += cant;

        _items[index]
                .precioUnitario =
            precioValor;

      } else {

        _items.add(
          ItemCompra(
            producto:
                producto!,
            cantidad:
                cant,
            precioUnitario:
                precioValor,
          ),
        );
      }
    });
  }

  Future<void>
      _registrarCompra() async {

    if (_proveedorId ==
        null) {

      _mensaje(
        'Selecciona un proveedor.',
      );

      return;
    }

    if (_items.isEmpty) {

      _mensaje(
        'Agrega productos a la compra.',
      );

      return;
    }

    setState(() {
      _guardando = true;
    });

    try {

      final compraId =
          await _service
              .registrarCompra(
        proveedorId:
            _proveedorId!,

        items:
            _items,

        impuestos:
            _impuesto,

        notas:
            _notas.text,

        estado:
            'recibida',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text(
            'Compra #$compraId registrada correctamente.',
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );

    } catch (e) {

      _mensaje(
        'No se pudo registrar: $e',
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

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content:
            Text(mensaje),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {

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
        title:
            const Text(
          'Nueva compra',
        ),
      ),

      body: ListView(

        padding:
            const EdgeInsets.all(
          20,
        ),

        children: [

          DropdownButtonFormField<
              int>(

            value:
                _proveedorId,

            isExpanded:
                true,

            decoration:
                const InputDecoration(
              labelText:
                  'Proveedor',
              border:
                  OutlineInputBorder(),
            ),

            items:
                _proveedores
                    .map(
              (
                proveedor,
              ) {

                return DropdownMenuItem<
                    int>(

                  value:
                      proveedor.id,

                  child:
                      Text(
                    proveedor
                        .nombreEmpresa,
                  ),
                );
              },
            ).toList(),

            onChanged:
                (
              value,
            ) {

              setState(() {
                _proveedorId =
                    value;
              });
            },
          ),

          const SizedBox(
            height: 20,
          ),

          Row(
            mainAxisAlignment:
                MainAxisAlignment
                    .spaceBetween,

            children: [

              const Text(
                'Productos',
                style:
                    TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              FilledButton.icon(
                onPressed:
                    _agregarProducto,

                icon:
                    const Icon(
                  Icons.add,
                ),

                label:
                    const Text(
                  'Agregar',
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 10,
          ),

          if (_items.isEmpty)

            const Card(
              child: Padding(
                padding:
                    EdgeInsets.all(
                  30,
                ),
                child: Center(
                  child:
                      Text(
                    'Agrega productos a la compra.',
                  ),
                ),
              ),
            )

          else

            ..._items.asMap().entries.map(
              (
                entry,
              ) {

                final index =
                    entry.key;

                final item =
                    entry.value;

                return Card(

                  child: ListTile(

                    title:
                        Text(
                      item.producto
                          .nombre,
                    ),

                    subtitle:
                        Text(
                      '${item.cantidad} × \$${item.precioUnitario.toStringAsFixed(2)}',
                    ),

                    trailing:
                        Row(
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
                          onPressed:
                              () {

                            setState(
                              () {

                                _items.removeAt(
                                  index,
                                );
                              },
                            );
                          },

                          icon:
                              const Icon(
                            Icons.delete_outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

          const SizedBox(
            height: 20,
          ),

          TextField(
            controller:
                _impuestos,

            keyboardType:
                const TextInputType
                    .numberWithOptions(
              decimal:
                  true,
            ),

            onChanged:
                (_) {
              setState(() {});
            },

            decoration:
                const InputDecoration(
              labelText:
                  'Impuestos',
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
                _notas,

            maxLines:
                3,

            decoration:
                const InputDecoration(
              labelText:
                  'Notas',
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(
            height: 25,
          ),

          Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(
                20,
              ),

              child: Column(

                children: [

                  _filaTotal(
                    'Subtotal',
                    _subtotal,
                  ),

                  _filaTotal(
                    'Impuestos',
                    _impuesto,
                  ),

                  const Divider(),

                  _filaTotal(
                    'TOTAL',
                    _total,
                    grande:
                        true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(
            height: 25,
          ),

          SizedBox(
            height:
                55,

            child:
                FilledButton.icon(

              onPressed:
                  _guardando
                      ? null
                      : _registrarCompra,

              icon:
                  const Icon(
                Icons.check_circle,
              ),

              label:
                  Text(
                _guardando
                    ? 'REGISTRANDO...'
                    : 'REGISTRAR Y RECIBIR COMPRA',
              ),
            ),
          ),

          const SizedBox(
            height: 30,
          ),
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
        vertical:
            6,
      ),

      child: Row(

        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,

        children: [

          Text(
            titulo,
            style:
                TextStyle(
              fontSize:
                  grande
                      ? 18
                      : 15,

              fontWeight:
                  grande
                      ? FontWeight.bold
                      : FontWeight.normal,
            ),
          ),

          Text(
            '\$${valor.toStringAsFixed(2)}',
            style:
                TextStyle(
              fontSize:
                  grande
                      ? 20
                      : 15,

              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}