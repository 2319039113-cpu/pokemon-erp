import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/resumen_financiero.dart';
import '../../services/finanzas_service.dart';

import 'gastos_screen.dart';

class FinanzasScreen extends StatefulWidget {
  const FinanzasScreen({
    super.key,
  });

  @override
  State<FinanzasScreen> createState() =>
      _FinanzasScreenState();
}

class _FinanzasScreenState
    extends State<FinanzasScreen> {
  final FinanzasService _service =
      FinanzasService();

  ResumenFinanciero? _resumen;

  DateTime _inicio = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );

  DateTime _fin = DateTime(
    DateTime.now().year,
    DateTime.now().month + 1,
    1,
  );

  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  // =========================================================
  // CARGAR RESUMEN FINANCIERO
  // =========================================================

  Future<void> _cargar() async {
    if (mounted) {
      setState(() {
        _cargando = true;
      });
    }

    try {
      final data =
          await _service.obtenerResumen(
        fechaInicio: _inicio,
        fechaFin: _fin,
      );

      if (!mounted) return;

      setState(() {
        _resumen =
            ResumenFinanciero.fromMap(
          data,
        );
      });
    } catch (e) {
      debugPrint(
        'Error cargando finanzas: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Error cargando finanzas: $e',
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

  // =========================================================
  // ABRIR GASTOS
  // =========================================================

  Future<void> _gastos() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const GastosScreen(),
      ),
    );

    await _cargar();
  }

  // =========================================================
  // MES ANTERIOR
  // =========================================================

  void _mesAnterior() {
    final nuevoInicio =
        DateTime(
      _inicio.year,
      _inicio.month - 1,
      1,
    );

    setState(() {
      _inicio = nuevoInicio;

      _fin = DateTime(
        nuevoInicio.year,
        nuevoInicio.month + 1,
        1,
      );
    });

    _cargar();
  }

  // =========================================================
  // MES SIGUIENTE
  // =========================================================

  void _mesSiguiente() {
    final siguiente =
        DateTime(
      _inicio.year,
      _inicio.month + 1,
      1,
    );

    final ahora =
        DateTime.now();

    final mesActual =
        DateTime(
      ahora.year,
      ahora.month,
      1,
    );

    if (siguiente.isAfter(
      mesActual,
    )) {
      return;
    }

    setState(() {
      _inicio = siguiente;

      _fin = DateTime(
        siguiente.year,
        siguiente.month + 1,
        1,
      );
    });

    _cargar();
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    final resumen =
        _resumen;

    // Se quitó el locale 'es' para evitar:
    // LocaleDataException:
    // Locale data has not been initialized

    final periodo = DateFormat(
      'MMMM yyyy',
    ).format(
      _inicio,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Finanzas',
        ),
        actions: [
          IconButton(
            tooltip: 'Gastos',
            onPressed: _gastos,
            icon: const Icon(
              Icons.money_off,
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

      body: RefreshIndicator(
        onRefresh: _cargar,

        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),

          padding:
              const EdgeInsets.all(16),

          children: [
            // =================================================
            // SELECTOR DE MES
            // =================================================

            Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 4,
                ),

                child: Row(
                  children: [
                    IconButton(
                      tooltip:
                          'Mes anterior',
                      onPressed:
                          _mesAnterior,
                      icon:
                          const Icon(
                        Icons.chevron_left,
                      ),
                    ),

                    Expanded(
                      child: Text(
                        periodo.toUpperCase(),
                        textAlign:
                            TextAlign.center,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style:
                            const TextStyle(
                          fontSize: 19,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),

                    IconButton(
                      tooltip:
                          'Mes siguiente',
                      onPressed:
                          _mesSiguiente,
                      icon:
                          const Icon(
                        Icons.chevron_right,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            // =================================================
            // CARGANDO
            // =================================================

            if (_cargando)
              const Padding(
                padding:
                    EdgeInsets.symmetric(
                  vertical: 70,
                ),
                child: Center(
                  child:
                      CircularProgressIndicator(),
                ),
              )

            // =================================================
            // SIN RESUMEN
            // =================================================

            else if (resumen == null)
              const Padding(
                padding:
                    EdgeInsets.symmetric(
                  vertical: 70,
                ),
                child: Center(
                  child: Text(
                    'No se pudo obtener el resumen financiero.',
                    textAlign:
                        TextAlign.center,
                  ),
                ),
              )

            // =================================================
            // DATOS
            // =================================================

            else ...[
              LayoutBuilder(
                builder: (
                  context,
                  constraints,
                ) {
                  final unaColumna =
                      constraints.maxWidth <
                          360;

                  if (unaColumna) {
                    return Column(
                      children: [
                        _tarjeta(
                          'Ingresos',
                          resumen.ingresos,
                          Icons.trending_up,
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        _tarjeta(
                          'Egresos',
                          resumen.egresos,
                          Icons.trending_down,
                        ),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: _tarjeta(
                          'Ingresos',
                          resumen.ingresos,
                          Icons.trending_up,
                        ),
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      Expanded(
                        child: _tarjeta(
                          'Egresos',
                          resumen.egresos,
                          Icons.trending_down,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(
                height: 10,
              ),

              LayoutBuilder(
                builder: (
                  context,
                  constraints,
                ) {
                  final unaColumna =
                      constraints.maxWidth <
                          360;

                  if (unaColumna) {
                    return Column(
                      children: [
                        _tarjeta(
                          'Compras',
                          resumen.compras,
                          Icons.shopping_cart,
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        _tarjeta(
                          'Gastos',
                          resumen.gastos,
                          Icons.money_off,
                        ),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: _tarjeta(
                          'Compras',
                          resumen.compras,
                          Icons.shopping_cart,
                        ),
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      Expanded(
                        child: _tarjeta(
                          'Gastos',
                          resumen.gastos,
                          Icons.money_off,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(
                height: 10,
              ),

              _tarjeta(
                'Utilidad',
                resumen.utilidad,
                Icons.account_balance_wallet,
                grande: true,
              ),

              const SizedBox(
                height: 25,
              ),

              // =================================================
              // OPERACIONES
              // =================================================

              const Text(
                'Operaciones',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 10,
              ),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading:
                          const CircleAvatar(
                        child: Icon(
                          Icons.point_of_sale,
                        ),
                      ),
                      title:
                          const Text(
                        'Ventas',
                      ),
                      subtitle:
                          const Text(
                        'Ventas completadas en el periodo',
                      ),
                      trailing:
                          Text(
                        '${resumen.ventasCount}',
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ),

                    const Divider(
                      height: 1,
                    ),

                    ListTile(
                      leading:
                          const CircleAvatar(
                        child: Icon(
                          Icons.shopping_cart,
                        ),
                      ),
                      title:
                          const Text(
                        'Compras recibidas',
                      ),
                      subtitle:
                          const Text(
                        'Compras recibidas en el periodo',
                      ),
                      trailing:
                          Text(
                        '${resumen.comprasCount}',
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ),

                    const Divider(
                      height: 1,
                    ),

                    ListTile(
                      leading:
                          const CircleAvatar(
                        child: Icon(
                          Icons.money_off,
                        ),
                      ),
                      title:
                          const Text(
                        'Gastos',
                      ),
                      subtitle:
                          const Text(
                        'Gastos activos registrados',
                      ),
                      trailing:
                          Text(
                        '${resumen.gastosCount}',
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 30,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // =========================================================
  // TARJETA FINANCIERA
  // =========================================================

  Widget _tarjeta(
    String titulo,
    double valor,
    IconData icono, {
    bool grande = false,
  }) {
    return Card(
      child: Padding(
        padding:
            EdgeInsets.symmetric(
          horizontal:
              grande ? 18 : 12,
          vertical:
              grande ? 22 : 18,
        ),

        child: Column(
          children: [
            Icon(
              icono,
              size:
                  grande ? 38 : 29,
            ),

            const SizedBox(
              height: 8,
            ),

            FittedBox(
              fit:
                  BoxFit.scaleDown,
              child: Text(
                '\$${valor.toStringAsFixed(2)}',
                maxLines: 1,
                style:
                    TextStyle(
                  fontSize:
                      grande ? 27 : 20,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(
              height: 5,
            ),

            Text(
              titulo,
              textAlign:
                  TextAlign.center,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}