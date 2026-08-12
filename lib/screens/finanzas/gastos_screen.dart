import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/gasto.dart';
import '../../services/finanzas_service.dart';

import 'gasto_form_screen.dart';

class GastosScreen
    extends StatefulWidget {
  const GastosScreen({
    super.key,
  });

  @override
  State<GastosScreen>
      createState() =>
          _GastosScreenState();
}

class _GastosScreenState
    extends State<GastosScreen> {
  final FinanzasService _service =
      FinanzasService();

  List<Gasto> _gastos = [];

  bool _cargando = true;

  @override
  void initState() {
    super.initState();

    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data =
          await _service.obtenerGastos();

      final gastos = data
          .map(
            (item) =>
                Gasto.fromMap(item),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        _gastos = gastos;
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
            const GastoFormScreen(),
      ),
    );

    if (resultado == true) {
      await _cargar();
    }
  }

  Future<void> _editar(
    Gasto gasto,
  ) async {
    final resultado =
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            GastoFormScreen(
          gasto: gasto,
        ),
      ),
    );

    if (resultado == true) {
      await _cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final total =
        _gastos
            .where(
              (gasto) =>
                  gasto.activo,
            )
            .fold<double>(
              0,
              (
                acumulado,
                gasto,
              ) =>
                  acumulado +
                  gasto.monto,
            );

    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Gastos'),
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _nuevo,
        icon:
            const Icon(Icons.add),
        label:
            const Text('Gasto'),
      ),

      body: RefreshIndicator(
        onRefresh: _cargar,

        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),
          padding:
              const EdgeInsets.all(16),

          children: [
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(20),

                child: Column(
                  children: [
                    const Icon(
                      Icons.money_off,
                      size: 35,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style:
                          const TextStyle(
                        fontSize: 26,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const Text(
                      'Gastos registrados',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (_cargando)
              const Padding(
                padding:
                    EdgeInsets.all(50),
                child: Center(
                  child:
                      CircularProgressIndicator(),
                ),
              )
            else if (_gastos.isEmpty)
              const Padding(
                padding:
                    EdgeInsets.all(60),
                child: Center(
                  child: Text(
                    'No hay gastos registrados.',
                  ),
                ),
              )
            else
              ..._gastos.map(
                _gastoCard,
              ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _gastoCard(
    Gasto gasto,
  ) {
    final fecha =
        DateFormat(
      'dd/MM/yyyy',
    ).format(
      gasto.fecha.toLocal(),
    );

    return Card(
      margin:
          const EdgeInsets.only(
        bottom: 10,
      ),

      child: ListTile(
        leading:
            CircleAvatar(
          child: Icon(
            gasto.activo
                ? Icons.money_off
                : Icons.block,
          ),
        ),

        title: Text(
          gasto.concepto,
          style:
              const TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(fecha),

            if (gasto.categoria !=
                null)
              Text(
                gasto.categoria!,
              ),

            Text(
              gasto.metodoPago,
            ),
          ],
        ),

        trailing: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          crossAxisAlignment:
              CrossAxisAlignment.end,
          children: [
            Text(
              '\$${gasto.monto.toStringAsFixed(2)}',
              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.bold,
                fontSize: 16,
              ),
            ),

            InkWell(
              onTap: () {
                _editar(gasto);
              },
              child:
                  const Icon(
                Icons.edit,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}