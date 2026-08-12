import 'package:flutter/material.dart';

import '../../models/proveedor.dart';
import '../../services/compra_service.dart';
import 'proveedor_form_screen.dart';

class ProveedoresScreen
    extends StatefulWidget {

  const ProveedoresScreen({
    super.key,
  });

  @override
  State<ProveedoresScreen>
      createState() =>
          _ProveedoresScreenState();
}

class _ProveedoresScreenState
    extends State<ProveedoresScreen> {

  final CompraService _service =
      CompraService();

  List<Proveedor> _proveedores = [];

  bool _cargando = true;

  @override
  void initState() {
    super.initState();

    _cargar();
  }

  Future<void> _cargar() async {

    try {

      final data =
          await _service
              .obtenerProveedores();

      final proveedores =
          data
              .map(
                (item) =>
                    Proveedor.fromMap(
                  item,
                ),
              )
              .toList();

      if (!mounted) return;

      setState(() {
        _proveedores =
            proveedores;

        _cargando = false;
      });

    } catch (e) {

      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      _mensaje(
        'Error cargando proveedores: $e',
      );
    }
  }

  Future<void> _nuevo() async {

    final resultado =
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const ProveedorFormScreen(),
      ),
    );

    if (resultado == true) {
      await _cargar();
    }
  }

  Future<void> _editar(
    Proveedor proveedor,
  ) async {

    final resultado =
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProveedorFormScreen(
          proveedor: proveedor,
        ),
      ),
    );

    if (resultado == true) {
      await _cargar();
    }
  }

  Future<void> _cambiarEstado(
    Proveedor proveedor,
  ) async {

    try {

      await _service
          .cambiarEstadoProveedor(
        id: proveedor.id,
        activo: !proveedor.activo,
      );

      await _cargar();

    } catch (e) {

      _mensaje(
        'Error: $e',
      );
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

    return Scaffold(

      appBar: AppBar(
        title:
            const Text(
          'Proveedores',
        ),
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _nuevo,

        icon:
            const Icon(
          Icons.add_business,
        ),

        label:
            const Text(
          'Proveedor',
        ),
      ),

      body: _cargando

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : RefreshIndicator(

              onRefresh: _cargar,

              child: _proveedores.isEmpty

                  ? ListView(
                      children: const [

                        SizedBox(
                          height: 250,
                        ),

                        Center(
                          child: Text(
                            'No hay proveedores.',
                          ),
                        ),
                      ],
                    )

                  : ListView.builder(

                      padding:
                          const EdgeInsets.all(
                        16,
                      ),

                      itemCount:
                          _proveedores.length,

                      itemBuilder:
                          (
                        context,
                        index,
                      ) {

                        final proveedor =
                            _proveedores[
                                index];

                        return Card(

                          margin:
                              const EdgeInsets.only(
                            bottom: 12,
                          ),

                          child: ListTile(

                            leading:
                                const CircleAvatar(
                              child: Icon(
                                Icons.local_shipping,
                              ),
                            ),

                            title: Text(
                              proveedor
                                  .nombreEmpresa,
                            ),

                            subtitle:
                                Column(

                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                if (proveedor
                                        .contacto !=
                                    null)
                                  Text(
                                    proveedor
                                        .contacto!,
                                  ),

                                if (proveedor
                                        .telefono !=
                                    null)
                                  Text(
                                    proveedor
                                        .telefono!,
                                  ),

                                Text(
                                  proveedor
                                          .activo
                                      ? 'Activo'
                                      : 'Inactivo',
                                  style:
                                      TextStyle(
                                    color:
                                        proveedor.activo
                                            ? Colors.green
                                            : Colors.red,
                                  ),
                                ),
                              ],
                            ),

                            trailing:
                                PopupMenuButton<
                                    String>(

                              onSelected:
                                  (
                                value,
                              ) {

                                if (value ==
                                    'editar') {
                                  _editar(
                                    proveedor,
                                  );
                                }

                                if (value ==
                                    'estado') {
                                  _cambiarEstado(
                                    proveedor,
                                  );
                                }
                              },

                              itemBuilder:
                                  (
                                context,
                              ) =>
                                      [

                                const PopupMenuItem(
                                  value:
                                      'editar',
                                  child:
                                      Text(
                                    'Editar',
                                  ),
                                ),

                                PopupMenuItem(
                                  value:
                                      'estado',
                                  child:
                                      Text(
                                    proveedor.activo
                                        ? 'Desactivar'
                                        : 'Activar',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}