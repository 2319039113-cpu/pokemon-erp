import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/venta.dart';
import '../../services/venta_service.dart';

import 'clientes_screen.dart';
import 'detalle_venta_screen.dart';
import 'nueva_venta_screen.dart';

class VentasScreen extends StatefulWidget {
  const VentasScreen({
    super.key,
  });

  @override
  State<VentasScreen> createState() =>
      _VentasScreenState();
}

class _VentasScreenState extends State<VentasScreen> {
  final VentaService _service = VentaService();

  final TextEditingController _buscar =
      TextEditingController();

  List<Venta> _ventas = [];
  List<Venta> _filtradas = [];

  bool _cargando = true;

  String _filtroEstado = 'todas';

  @override
  void initState() {
    super.initState();

    _buscar.addListener(_filtrar);

    _cargar();
  }

  @override
  void dispose() {
    _buscar.removeListener(_filtrar);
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
          await _service.obtenerVentas();

      final ventas = data
          .map(
            (item) => Venta.fromMap(item),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        _ventas = ventas;
      });

      _filtrar();
    } catch (e) {
      _mensaje(
        'Error cargando ventas: $e',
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

    final resultados =
        _ventas.where((venta) {
      final coincideEstado =
          _filtroEstado == 'todas' ||
              venta.estado == _filtroEstado;

      final coincideBusqueda =
          texto.isEmpty ||
              (venta.folio ?? '')
                  .toLowerCase()
                  .contains(texto) ||
              (venta.cliente ?? '')
                  .toLowerCase()
                  .contains(texto) ||
              venta.metodoPago
                  .toLowerCase()
                  .contains(texto);

      return coincideEstado &&
          coincideBusqueda;
    }).toList();

    setState(() {
      _filtradas = resultados;
    });
  }

  Future<void> _nuevaVenta() async {
    final resultado =
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const NuevaVentaScreen(),
      ),
    );

    if (resultado == true) {
      await _cargar();
    }
  }

  Future<void> _clientes() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const ClientesScreen(),
      ),
    );
  }

  Future<void> _detalle(
    Venta venta,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DetalleVentaScreen(
          venta: venta,
        ),
      ),
    );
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
    final totalVentas =
        _ventas.fold<double>(
      0,
      (
        total,
        venta,
      ) =>
          total + venta.total,
    );

    final ventasCompletadas =
        _ventas
            .where(
              (venta) =>
                  venta.estado ==
                  'completada',
            )
            .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ventas',
        ),
        actions: [
          IconButton(
            tooltip: 'Clientes',
            onPressed: _clientes,
            icon: const Icon(
              Icons.people,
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
        onPressed: _nuevaVenta,
        icon: const Icon(
          Icons.point_of_sale,
        ),
        label: const Text(
          'Nueva venta',
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _cargar,

        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),

          padding:
              const EdgeInsets.all(16),

          children: [
            Row(
              children: [
                Expanded(
                  child: _resumenCard(
                    'Ventas',
                    '${_ventas.length}',
                    Icons.receipt_long,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: _resumenCard(
                    'Completadas',
                    '$ventasCompletadas',
                    Icons.check_circle_outline,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            _resumenCard(
              'Total vendido',
              '\$${totalVentas.toStringAsFixed(2)}',
              Icons.attach_money,
            ),

            const SizedBox(height: 20),

            TextField(
              controller: _buscar,
              decoration: InputDecoration(
                labelText:
                    'Buscar venta',
                hintText:
                    'Folio, cliente o método de pago',
                prefixIcon:
                    const Icon(Icons.search),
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
                  value: 'completada',
                  child:
                      Text('Completadas'),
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
              'Ventas (${_filtradas.length})',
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
                    'No se encontraron ventas.',
                  ),
                ),
              )
            else
              ..._filtradas.map(
                _ventaCard,
              ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _resumenCard(
    String titulo,
    String valor,
    IconData icono,
  ) {
    return Card(
      child: Padding(
        padding:
            const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(
              icono,
              size: 30,
            ),

            const SizedBox(height: 7),

            FittedBox(
              child: Text(
                valor,
                style:
                    const TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),

            Text(titulo),
          ],
        ),
      ),
    );
  }

  Widget _ventaCard(
    Venta venta,
  ) {
    final fecha = DateFormat(
      'dd/MM/yyyy HH:mm',
    ).format(
      venta.fecha.toLocal(),
    );

    return Card(
      margin:
          const EdgeInsets.only(
        bottom: 12,
      ),

      child: InkWell(
        borderRadius:
            BorderRadius.circular(12),

        onTap: () {
          _detalle(venta);
        },

        child: Padding(
          padding:
              const EdgeInsets.all(16),

          child: Row(
            children: [
              CircleAvatar(
                child: Icon(
                  venta.estado ==
                          'completada'
                      ? Icons
                          .check_circle_outline
                      : Icons.block,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      venta.folio ??
                          'Venta #${venta.id}',
                      style:
                          const TextStyle(
                        fontSize: 17,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    Text(
                      venta.cliente ??
                          'Público general',
                    ),

                    Text(
                      fecha,
                      style:
                          const TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Pago: ${_nombreMetodoPago(venta.metodoPago)}',
                    ),

                    const SizedBox(height: 5),

                    Chip(
                      label: Text(
                        venta.estado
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
                    '\$${venta.total.toStringAsFixed(2)}',
                    style:
                        const TextStyle(
                      fontSize: 17,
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

  String _nombreMetodoPago(
    String metodo,
  ) {
    switch (metodo) {
      case 'efectivo':
        return 'Efectivo';

      case 'tarjeta':
        return 'Tarjeta';

      case 'transferencia':
        return 'Transferencia';

      default:
        return 'Otro';
    }
  }
}