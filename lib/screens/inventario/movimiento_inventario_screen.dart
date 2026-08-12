import 'package:flutter/material.dart';

import '../../models/producto.dart';
import '../../services/inventario_service.dart';

class MovimientoInventarioScreen
    extends StatefulWidget {
  final Producto producto;

  const MovimientoInventarioScreen({
    super.key,
    required this.producto,
  });

  @override
  State<MovimientoInventarioScreen>
      createState() =>
          _MovimientoInventarioScreenState();
}

class _MovimientoInventarioScreenState
    extends State<
        MovimientoInventarioScreen> {
  final InventarioService _service =
      InventarioService();

  final TextEditingController
      _cantidad =
      TextEditingController();

  final TextEditingController
      _motivo =
      TextEditingController();

  String _tipo = 'entrada';

  bool _cargando = false;

  @override
  void dispose() {
    _cantidad.dispose();
    _motivo.dispose();

    super.dispose();
  }

  Future<void>
      _registrar() async {
    final cantidad =
        int.tryParse(
      _cantidad.text,
    );

    if (cantidad == null ||
        cantidad < 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Cantidad inválida.',
          ),
        ),
      );

      return;
    }

    if (_tipo != 'ajuste' &&
        cantidad == 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'La cantidad debe ser mayor a cero.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _cargando = true;
    });

    try {
      await _service
          .registrarMovimiento(
        productoId:
            widget.producto.id,
        tipo: _tipo,
        cantidad: cantidad,
        motivo: _motivo.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Movimiento registrado.',
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Error: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  String _textoCantidad() {
    if (_tipo == 'ajuste') {
      return 'Nuevo stock';
    }

    return 'Cantidad';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text(
          'Movimiento de inventario',
        ),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding:
                  const EdgeInsets.all(
                20,
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.inventory_2,
                    size: 50,
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Text(
                    widget
                        .producto.nombre,
                    style:
                        const TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  Text(
                    widget
                        .producto.codigo,
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  Text(
                    'Stock actual: ${widget.producto.stock}',
                    style:
                        const TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          DropdownButtonFormField<
              String>(
            value: _tipo,
            decoration:
                const InputDecoration(
              labelText:
                  'Tipo de movimiento',
              border:
                  OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'entrada',
                child:
                    Text('Entrada'),
              ),
              DropdownMenuItem(
                value: 'salida',
                child:
                    Text('Salida'),
              ),
              DropdownMenuItem(
                value: 'ajuste',
                child:
                    Text('Ajuste'),
              ),
            ],
            onChanged: (value) {
              if (value == null) {
                return;
              }

              setState(() {
                _tipo = value;
              });
            },
          ),

          const SizedBox(
            height: 15,
          ),

          TextField(
            controller:
                _cantidad,
            keyboardType:
                TextInputType.number,
            decoration:
                InputDecoration(
              labelText:
                  _textoCantidad(),
              border:
                  const OutlineInputBorder(),
            ),
          ),

          const SizedBox(
            height: 15,
          ),

          TextField(
            controller: _motivo,
            maxLines: 3,
            decoration:
                const InputDecoration(
              labelText:
                  'Motivo / descripción',
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(
            height: 30,
          ),

          SizedBox(
            height: 52,
            child:
                FilledButton.icon(
              onPressed:
                  _cargando
                      ? null
                      : _registrar,
              icon: const Icon(
                Icons.save,
              ),
              label: Text(
                _cargando
                    ? 'GUARDANDO...'
                    : 'REGISTRAR MOVIMIENTO',
              ),
            ),
          ),
        ],
      ),
    );
  }
}