import 'package:flutter/material.dart';

import '../../models/proveedor.dart';
import '../../services/compra_service.dart';

class ProveedorFormScreen
    extends StatefulWidget {

  final Proveedor? proveedor;

  const ProveedorFormScreen({
    super.key,
    this.proveedor,
  });

  @override
  State<ProveedorFormScreen>
      createState() =>
          _ProveedorFormScreenState();
}

class _ProveedorFormScreenState
    extends State<ProveedorFormScreen> {

  final CompraService _service =
      CompraService();

  final _formKey =
      GlobalKey<FormState>();

  final _empresa =
      TextEditingController();

  final _contacto =
      TextEditingController();

  final _telefono =
      TextEditingController();

  final _email =
      TextEditingController();

  final _direccion =
      TextEditingController();

  final _rfc =
      TextEditingController();

  final _notas =
      TextEditingController();

  bool _guardando = false;

  bool get _editando =>
      widget.proveedor != null;

  @override
  void initState() {
    super.initState();

    final p =
        widget.proveedor;

    if (p != null) {

      _empresa.text =
          p.nombreEmpresa;

      _contacto.text =
          p.contacto ?? '';

      _telefono.text =
          p.telefono ?? '';

      _email.text =
          p.email ?? '';

      _direccion.text =
          p.direccion ?? '';

      _rfc.text =
          p.rfc ?? '';

      _notas.text =
          p.notas ?? '';
    }
  }

  @override
  void dispose() {

    _empresa.dispose();
    _contacto.dispose();
    _telefono.dispose();
    _email.dispose();
    _direccion.dispose();
    _rfc.dispose();
    _notas.dispose();

    super.dispose();
  }

  Future<void> _guardar() async {

    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {

      if (_editando) {

        await _service
            .editarProveedor(
          id:
              widget.proveedor!.id,

          nombreEmpresa:
              _empresa.text,

          contacto:
              _contacto.text,

          telefono:
              _telefono.text,

          email:
              _email.text,

          direccion:
              _direccion.text,

          rfc:
              _rfc.text,

          notas:
              _notas.text,
        );

      } else {

        await _service
            .crearProveedor(
          nombreEmpresa:
              _empresa.text,

          contacto:
              _contacto.text,

          telefono:
              _telefono.text,

          email:
              _email.text,

          direccion:
              _direccion.text,

          rfc:
              _rfc.text,

          notas:
              _notas.text,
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
          content:
              Text(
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
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      appBar: AppBar(
        title: Text(
          _editando
              ? 'Editar proveedor'
              : 'Nuevo proveedor',
        ),
      ),

      body: Form(

        key: _formKey,

        child: ListView(

          padding:
              const EdgeInsets.all(
            20,
          ),

          children: [

            TextFormField(
              controller:
                  _empresa,

              decoration:
                  const InputDecoration(
                labelText:
                    'Empresa *',
                border:
                    OutlineInputBorder(),
              ),

              validator:
                  (value) {

                if (value == null ||
                    value
                        .trim()
                        .isEmpty) {

                  return 'Ingresa el nombre de la empresa';
                }

                return null;
              },
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _contacto,

              decoration:
                  const InputDecoration(
                labelText:
                    'Contacto',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _telefono,

              keyboardType:
                  TextInputType.phone,

              decoration:
                  const InputDecoration(
                labelText:
                    'Teléfono',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _email,

              keyboardType:
                  TextInputType
                      .emailAddress,

              decoration:
                  const InputDecoration(
                labelText:
                    'Correo',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _rfc,

              textCapitalization:
                  TextCapitalization
                      .characters,

              decoration:
                  const InputDecoration(
                labelText:
                    'RFC',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _direccion,

              maxLines: 2,

              decoration:
                  const InputDecoration(
                labelText:
                    'Dirección',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _notas,

              maxLines: 3,

              decoration:
                  const InputDecoration(
                labelText:
                    'Notas',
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
                          : 'CREAR PROVEEDOR',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}