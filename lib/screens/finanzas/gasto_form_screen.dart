import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/gasto.dart';
import '../../services/finanzas_service.dart';

class GastoFormScreen
    extends StatefulWidget {
  final Gasto? gasto;

  const GastoFormScreen({
    super.key,
    this.gasto,
  });

  @override
  State<GastoFormScreen> createState() =>
      _GastoFormScreenState();
}

class _GastoFormScreenState
    extends State<GastoFormScreen> {
  final FinanzasService _service =
      FinanzasService();

  final _formKey =
      GlobalKey<FormState>();

  final _concepto =
      TextEditingController();

  final _descripcion =
      TextEditingController();

  final _monto =
      TextEditingController();

  final _categoria =
      TextEditingController();

  final _referencia =
      TextEditingController();

  DateTime _fecha =
      DateTime.now();

  String _metodoPago =
      'efectivo';

  bool _guardando = false;

  bool get _editando =>
      widget.gasto != null;

  @override
  void initState() {
    super.initState();

    final gasto =
        widget.gasto;

    if (gasto != null) {
      _concepto.text =
          gasto.concepto;

      _descripcion.text =
          gasto.descripcion ?? '';

      _monto.text =
          gasto.monto
              .toStringAsFixed(2);

      _categoria.text =
          gasto.categoria ?? '';

      _referencia.text =
          gasto.referencia ?? '';

      _fecha =
          gasto.fecha;

      _metodoPago =
          gasto.metodoPago;
    }
  }

  @override
  void dispose() {
    _concepto.dispose();
    _descripcion.dispose();
    _monto.dispose();
    _categoria.dispose();
    _referencia.dispose();

    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final nuevaFecha =
        await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate:
          DateTime.now().add(
        const Duration(
          days: 3650,
        ),
      ),
    );

    if (nuevaFecha == null) {
      return;
    }

    setState(() {
      _fecha = DateTime(
        nuevaFecha.year,
        nuevaFecha.month,
        nuevaFecha.day,
        DateTime.now().hour,
        DateTime.now().minute,
      );
    });
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    final monto =
        double.tryParse(
      _monto.text.trim(),
    );

    if (monto == null ||
        monto <= 0) {
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      if (_editando) {
        await _service.editarGasto(
          id:
              widget.gasto!.id,
          concepto:
              _concepto.text,
          descripcion:
              _descripcion.text,
          monto:
              monto,
          fecha:
              _fecha,
          categoria:
              _categoria.text,
          metodoPago:
              _metodoPago,
          referencia:
              _referencia.text,
        );
      } else {
        await _service.crearGasto(
          concepto:
              _concepto.text,
          descripcion:
              _descripcion.text,
          monto:
              monto,
          fecha:
              _fecha,
          categoria:
              _categoria.text,
          metodoPago:
              _metodoPago,
          referencia:
              _referencia.text,
        );
      }

      if (!mounted) return;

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
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fechaTexto =
        DateFormat(
      'dd/MM/yyyy',
    ).format(_fecha);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editando
              ? 'Editar gasto'
              : 'Nuevo gasto',
        ),
      ),

      body: Form(
        key: _formKey,

        child: ListView(
          padding:
              const EdgeInsets.all(20),

          children: [
            TextFormField(
              controller: _concepto,
              decoration:
                  const InputDecoration(
                labelText:
                    'Concepto',
                prefixIcon:
                    Icon(Icons.description),
                border:
                    OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null ||
                    value
                        .trim()
                        .isEmpty) {
                  return 'Ingresa el concepto';
                }

                return null;
              },
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: _descripcion,
              maxLines: 3,
              decoration:
                  const InputDecoration(
                labelText:
                    'Descripción',
                prefixIcon:
                    Icon(Icons.notes),
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: _monto,
              keyboardType:
                  const TextInputType
                      .numberWithOptions(
                decimal: true,
              ),
              decoration:
                  const InputDecoration(
                labelText:
                    'Monto',
                prefixText: '\$ ',
                prefixIcon:
                    Icon(Icons.attach_money),
                border:
                    OutlineInputBorder(),
              ),
              validator: (value) {
                final monto =
                    double.tryParse(
                  value ?? '',
                );

                if (monto == null ||
                    monto <= 0) {
                  return 'Monto inválido';
                }

                return null;
              },
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: _categoria,
              decoration:
                  const InputDecoration(
                labelText:
                    'Categoría',
                hintText:
                    'Ej. Renta, servicios...',
                prefixIcon:
                    Icon(Icons.category),
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<
                String>(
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
                if (value == null) {
                  return;
                }

                setState(() {
                  _metodoPago =
                      value;
                });
              },
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller:
                  _referencia,
              decoration:
                  const InputDecoration(
                labelText:
                    'Referencia',
                hintText:
                    'Opcional',
                prefixIcon:
                    Icon(Icons.numbers),
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            ListTile(
              shape:
                  RoundedRectangleBorder(
                side:
                    const BorderSide(
                  color: Colors.grey,
                ),
                borderRadius:
                    BorderRadius.circular(
                  4,
                ),
              ),
              leading:
                  const Icon(
                Icons.calendar_month,
              ),
              title:
                  const Text(
                'Fecha',
              ),
              subtitle:
                  Text(fechaTexto),
              trailing:
                  const Icon(
                Icons.edit_calendar,
              ),
              onTap:
                  _seleccionarFecha,
            ),

            const SizedBox(height: 30),

            SizedBox(
              height: 55,
              child:
                  FilledButton.icon(
                onPressed:
                    _guardando
                        ? null
                        : _guardar,
                icon:
                    const Icon(
                  Icons.save,
                ),
                label: Text(
                  _guardando
                      ? 'GUARDANDO...'
                      : _editando
                          ? 'GUARDAR CAMBIOS'
                          : 'REGISTRAR GASTO',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}