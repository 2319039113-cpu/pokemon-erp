import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/inventario_service.dart';

class HistorialInventarioScreen extends StatefulWidget {
  const HistorialInventarioScreen({super.key});

  @override
  State<HistorialInventarioScreen> createState() =>
      _HistorialInventarioScreenState();
}

class _HistorialInventarioScreenState
    extends State<HistorialInventarioScreen> {
  final InventarioService _service = InventarioService();

  List<Map<String, dynamic>> _movimientos = [];

  bool _cargando = true;

  @override
  void initState() {
    super.initState();

    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data =
          await _service.obtenerTodosMovimientos();

      if (!mounted) return;

      setState(() {
        _movimientos = data;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error cargando historial: $e',
          ),
        ),
      );
    }
  }

  IconData _iconoTipo(String tipo) {
    switch (tipo) {
      case 'entrada':
        return Icons.add_circle;

      case 'salida':
        return Icons.remove_circle;

      case 'ajuste':
        return Icons.tune;

      default:
        return Icons.inventory;
    }
  }

  String _nombreTipo(String tipo) {
    switch (tipo) {
      case 'entrada':
        return 'Entrada';

      case 'salida':
        return 'Salida';

      case 'ajuste':
        return 'Ajuste';

      default:
        return tipo;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Historial de inventario',
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _cargar,
        child: _cargando
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : _movimientos.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 250),
                      Center(
                        child: Text(
                          'No hay movimientos registrados',
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _movimientos.length,
                    itemBuilder: (context, index) {
                      final movimiento = _movimientos[index];

                      final producto =
                          movimiento['productos'];

                      final usuario =
                          movimiento['profiles'];

                      final fecha = DateTime.parse(
                        movimiento['creado_en'],
                      ).toLocal();

                      final fechaTexto = DateFormat(
                        'dd/MM/yyyy HH:mm',
                      ).format(fecha);

                      final tipo =
                          movimiento['tipo'] ?? '';

                      return Card(
                        margin: const EdgeInsets.only(
                          bottom: 12,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Icon(
                              _iconoTipo(tipo),
                            ),
                          ),
                          title: Text(
                            producto?['nombre'] ??
                                'Producto',
                          ),
                          subtitle: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                _nombreTipo(tipo),
                              ),

                              Text(
                                'Cantidad: ${movimiento['cantidad']}',
                              ),

                              Text(
                                '${movimiento['stock_anterior']} → ${movimiento['stock_nuevo']}',
                              ),

                              if (movimiento['motivo'] != null &&
                                  movimiento['motivo']
                                      .toString()
                                      .isNotEmpty)
                                Text(
                                  'Motivo: ${movimiento['motivo']}',
                                ),

                              if (usuario != null)
                                Text(
                                  'Usuario: ${usuario['nombre'] ?? ''} ${usuario['apellido'] ?? ''}',
                                ),

                              Text(fechaTexto),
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