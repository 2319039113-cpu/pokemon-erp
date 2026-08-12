import 'package:flutter/material.dart';

import '../../models/cliente.dart';
import '../../services/venta_service.dart';

class ClienteFormScreen
    extends StatefulWidget {
  final Cliente? cliente;

  const ClienteFormScreen({
    super.key,
    this.cliente,
  });

  @override
  State<ClienteFormScreen>
      createState() =>
          _ClienteFormScreenState();
}

class _ClienteFormScreenState
    extends State<ClienteFormScreen> {
  final VentaService _service =
      VentaService();

  final _nombre =
      TextEditingController();

  final _apellido =
      TextEditingController();

  final _telefono =
      TextEditingController();

  final _email =
      TextEditingController();

  final _direccion =
      TextEditingController();

  bool _guardando = false;

  @override
  void initState() {
    super.initState();

    final cliente =
        widget.cliente;

    if (cliente != null) {
      _nombre.text =
          cliente.nombre;

      _apellido.text =
          cliente.apellido ?? '';

      _telefono.text =
          cliente.telefono ?? '';

      _email.text =
          cliente.email ?? '';

      _direccion.text =
          cliente.direccion ?? '';
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _telefono.dispose();
    _email.dispose();
    _direccion.dispose();

    super.dispose();
  }

  Future<void> _guardar() async {
    if (_nombre.text
        .trim()
        .isEmpty) {
      return;
    }

    setState(() {
      _guardando = true;
    });

    try {
      if (widget.cliente != null) {
        await _service
            .editarCliente(
          id:
              widget.cliente!.id,
          nombre:
              _nombre.text,
          apellido:
              _apellido.text,
          telefono:
              _telefono.text,
          email:
              _email.text,
          direccion:
              _direccion.text,
        );
      } else {
        await _service
            .crearCliente(
          nombre:
              _nombre.text,
          apellido:
              _apellido.text,
          telefono:
              _telefono.text,
          email:
              _email.text,
          direccion:
              _direccion.text,
        );
      }

      if (!mounted) return;

      Navigator.pop(
        context,
        true,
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.cliente == null
              ? 'Nuevo cliente'
              : 'Editar cliente',
        ),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _nombre,
            decoration:
                const InputDecoration(
              labelText: 'Nombre',
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: _apellido,
            decoration:
                const InputDecoration(
              labelText: 'Apellido',
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: _telefono,
            decoration:
                const InputDecoration(
              labelText: 'Teléfono',
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: _email,
            decoration:
                const InputDecoration(
              labelText: 'Correo',
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: _direccion,
            decoration:
                const InputDecoration(
              labelText: 'Dirección',
              border:
                  OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 25),

          FilledButton(
            onPressed:
                _guardando
                    ? null
                    : _guardar,
            child: Text(
              _guardando
                  ? 'GUARDANDO...'
                  : 'GUARDAR CLIENTE',
            ),
          ),
        ],
      ),
    );
  }
}