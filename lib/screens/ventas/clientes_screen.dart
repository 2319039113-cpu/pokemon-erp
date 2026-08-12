import 'package:flutter/material.dart';

import '../../models/cliente.dart';
import '../../services/venta_service.dart';

import 'cliente_form_screen.dart';

class ClientesScreen
    extends StatefulWidget {
  const ClientesScreen({
    super.key,
  });

  @override
  State<ClientesScreen>
      createState() =>
          _ClientesScreenState();
}

class _ClientesScreenState
    extends State<ClientesScreen> {
  final VentaService _service =
      VentaService();

  List<Cliente> _clientes = [];

  bool _cargando = true;

  @override
  void initState() {
    super.initState();

    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data =
          await _service.obtenerClientes();

      final clientes = data
          .map(
            (item) =>
                Cliente.fromMap(item),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        _clientes = clientes;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
      });
    }
  }

  Future<void> _nuevo() async {
    final resultado =
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const ClienteFormScreen(),
      ),
    );

    if (resultado == true) {
      _cargar();
    }
  }

  Future<void> _editar(
    Cliente cliente,
  ) async {
    final resultado =
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ClienteFormScreen(
          cliente: cliente,
        ),
      ),
    );

    if (resultado == true) {
      _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Clientes'),
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _nuevo,
        icon:
            const Icon(Icons.person_add),
        label:
            const Text('Cliente'),
      ),
      body: _cargando
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : ListView.builder(
              padding:
                  const EdgeInsets.all(16),
              itemCount:
                  _clientes.length,
              itemBuilder:
                  (context, index) {
                final cliente =
                    _clientes[index];

                return Card(
                  child: ListTile(
                    leading:
                        const CircleAvatar(
                      child:
                          Icon(Icons.person),
                    ),
                    title: Text(
                      cliente.nombreCompleto,
                    ),
                    subtitle:
                        Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        if (cliente.telefono !=
                            null)
                          Text(
                            cliente.telefono!,
                          ),
                        if (cliente.email !=
                            null)
                          Text(
                            cliente.email!,
                          ),
                      ],
                    ),
                    trailing:
                        IconButton(
                      icon:
                          const Icon(
                        Icons.edit,
                      ),
                      onPressed: () {
                        _editar(cliente);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}