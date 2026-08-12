import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/compra.dart';
import '../../services/compra_service.dart';

import 'detalle_compra_screen.dart';
import 'nueva_compra_screen.dart';
import 'proveedores_screen.dart';

class ComprasScreen extends StatefulWidget {
  const ComprasScreen({
    super.key,
  });

  @override
  State<ComprasScreen> createState() =>
      _ComprasScreenState();
}

class _ComprasScreenState
    extends State<ComprasScreen> {
  final CompraService _service =
      CompraService();

  List<Compra> _compras = [];
  List<Compra> _filtradas = [];

  bool _cargando = true;

  String _filtroEstado = 'todas';

  final TextEditingController _buscar =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    _buscar.addListener(
      _filtrar,
    );

    _cargar();
  }

  @override
  void dispose() {
    _buscar.removeListener(
      _filtrar,
    );

    _buscar.dispose();

    super.dispose();
  }

  Future<void> _cargar() async {
    if (mounted) {
      setState(() {
        _cargando = true;
      });
    }

    try {
      final data =
          await _service.obtenerCompras();

      final compras = data
          .map(
            (item) =>
                Compra.fromMap(item),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        _compras = compras;
      });

      _filtrar();
    } catch (e) {
      _mensaje(
        'Error cargando compras: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  void _filtrar() {
    if (!mounted) return;

    final texto =
        _buscar.text.trim().toLowerCase();

    setState(() {
      _filtradas =
          _compras.where((compra) {
        final coincideEstado =
            _filtroEstado == 'todas' ||
                compra.estado ==
                    _filtroEstado;

        final coincideBusqueda =
            texto.isEmpty ||
                (compra.folio ?? '')
                    .toLowerCase()
                    .contains(texto) ||
                (compra.proveedor ?? '')
                    .toLowerCase()
                    .contains(texto);

        return coincideEstado &&
            coincideBusqueda;
      }).toList();
    });
  }

  Future<void> _nuevaCompra() async {
    final resultado =
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const NuevaCompraScreen(),
      ),
    );

    if (resultado == true) {
      await _cargar();
    }
  }

  Future<void> _abrirProveedores() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const ProveedoresScreen(),
      ),
    );
  }

  Future<void> _abrirDetalle(
    Compra compra,
  ) async {
    final resultado =
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DetalleCompraScreen(
          compra: compra,
        ),
      ),
    );

    if (resultado == true) {
      await _cargar();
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
    final totalCompras =
        _compras.fold<double>(
      0,
      (
        total,
        compra,
      ) =>
          total + compra.total,
    );

    final pendientes =
        _compras
            .where(
              (compra) =>
                  compra.estaPendiente,
            )
            .length;

    final recibidas =
        _compras
            .where(
              (compra) =>
                  compra.estaRecibida,
            )
            .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Compras',
        ),
        actions: [
          IconButton(
            tooltip: 'Proveedores',
            onPressed:
                _abrirProveedores,
            icon: const Icon(
              Icons.local_shipping,
            ),
          ),

          IconButton(
            tooltip: 'Actualizar',
            onPressed: _cargar,
            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _nuevaCompra,
        icon: const Icon(
          Icons.add_shopping_cart,
        ),
        label: const Text(
          'Nueva compra',
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _cargar,

        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),

          children: [
            Row(
              children: [
                Expanded(
                  child: _resumen(
                    'Compras',
                    '${_compras.length}',
                    Icons.shopping_cart,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: _resumen(
                    'Pendientes',
                    '$pendientes',
                    Icons.schedule,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: _resumen(
                    'Recibidas',
                    '$recibidas',
                    Icons.check_circle_outline,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            _resumen(
              'Total comprado',
              '\$${totalCompras.toStringAsFixed(2)}',
              Icons.attach_money,
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _buscar,
              decoration:
                  InputDecoration(
                labelText:
                    'Buscar compra',
                hintText:
                    'Folio o proveedor',
                prefixIcon:
                    const Icon(
                  Icons.search,
                ),
                suffixIcon:
                    _buscar.text.isNotEmpty
                        ? IconButton(
                            onPressed:
                                _buscar.clear,
                            icon:
                                const Icon(
                              Icons.clear,
                            ),
                          )
                        : null,
                border:
                    const OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue:
                  _filtroEstado,
              decoration:
                  const InputDecoration(
                labelText:
                    'Filtrar por estado',
                prefixIcon:
                    Icon(Icons.filter_alt),
                border:
                    OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'todas',
                  child:
                      Text('Todas'),
                ),
                DropdownMenuItem(
                  value: 'pendiente',
                  child:
                      Text('Pendientes'),
                ),
                DropdownMenuItem(
                  value: 'recibida',
                  child:
                      Text('Recibidas'),
                ),
                DropdownMenuItem(
                  value: 'cancelada',
                  child:
                      Text('Canceladas'),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;

                _filtroEstado = value;

                _filtrar();
              },
            ),

            const SizedBox(height: 20),

            Text(
              'Compras (${_filtradas.length})',
              style: const TextStyle(
                fontSize: 19,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            if (_cargando)
              const Padding(
                padding:
                    EdgeInsets.all(50),
                child: Center(
                  child:
                      CircularProgressIndicator(),
                ),
              )
            else if (_filtradas.isEmpty)
              const Padding(
                padding:
                    EdgeInsets.all(60),
                child: Center(
                  child: Text(
                    'No se encontraron compras.',
                  ),
                ),
              )
            else
              ..._filtradas.map(
                _compraCard,
              ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _resumen(
    String titulo,
    String valor,
    IconData icono,
  ) {
    return Card(
      child: Padding(
        padding:
            const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icono,
              size: 29,
            ),

            const SizedBox(height: 7),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valor,
                style:
                    const TextStyle(
                  fontSize: 21,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),

            FittedBox(
              child: Text(
                titulo,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compraCard(
    Compra compra,
  ) {
    final fecha = DateFormat(
      'dd/MM/yyyy HH:mm',
    ).format(
      compra.fecha.toLocal(),
    );

    IconData icono;

    if (compra.estaPendiente) {
      icono = Icons.schedule;
    } else if (compra.estaRecibida) {
      icono =
          Icons.check_circle_outline;
    } else {
      icono = Icons.block;
    }

    return Card(
      margin:
          const EdgeInsets.only(bottom: 12),

      child: InkWell(
        borderRadius:
            BorderRadius.circular(12),

        onTap: () {
          _abrirDetalle(
            compra,
          );
        },

        child: Padding(
          padding:
              const EdgeInsets.all(16),

          child: Row(
            children: [
              CircleAvatar(
                child: Icon(icono),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      compra.folio ??
                          'Compra #${compra.id}',
                      style:
                          const TextStyle(
                        fontSize: 17,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    Text(
                      compra.proveedor ??
                          'Sin proveedor',
                    ),

                    Text(
                      fecha,
                      style:
                          const TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Chip(
                      label: Text(
                        compra.estado
                            .toUpperCase(),
                      ),
                      visualDensity:
                          VisualDensity.compact,
                    ),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${compra.total.toStringAsFixed(2)}',
                    style:
                        const TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Icon(
                    Icons.chevron_right,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}