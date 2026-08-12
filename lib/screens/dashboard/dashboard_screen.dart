import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/dashboard_resumen.dart';
import '../../models/venta_dia.dart';

import '../../services/auth_service.dart';
import '../../services/dashboard_service.dart';
import '../../services/usuario_service.dart';

import '../compras/compras_screen.dart';
import '../finanzas/finanzas_screen.dart';
import '../inventario/inventario_screen.dart';
import '../../usuarios/usuarios_screen.dart';
import '../ventas/clientes_screen.dart';
import '../ventas/ventas_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
  });

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService();
  final UsuarioService _usuarioService = UsuarioService();
  final DashboardService _dashboardService = DashboardService();

  String? _nombre;
  String? _rol;

  DashboardResumen? _resumen;

  List<VentaDia> _ventas7Dias = [];

  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDashboard();
  }

  // =========================================================
  // CARGAR DASHBOARD
  // =========================================================

  Future<void> _cargarDashboard() async {
    if (mounted) {
      setState(() {
        _cargando = true;
      });
    }

    try {
      final perfil =
          await _usuarioService.obtenerMiPerfil();

      final resumenData =
          await _dashboardService.obtenerResumen();

      final ventasData =
          await _dashboardService.obtenerVentasUltimos7Dias();

      if (!mounted) return;

      final roles = perfil?['roles'];

      String? nombreRol;

      if (roles is Map) {
        nombreRol = roles['nombre']?.toString();
      } else if (roles is List && roles.isNotEmpty) {
        nombreRol =
            roles.first['nombre']?.toString();
      }

      setState(() {
        _nombre =
            perfil?['nombre']?.toString();

        _rol = nombreRol;

        _resumen =
            DashboardResumen.fromMap(
          resumenData,
        );

        _ventas7Dias = ventasData
            .map(
              (item) =>
                  VentaDia.fromMap(item),
            )
            .toList();

        _cargando = false;
      });
    } catch (e) {
      debugPrint(
        'Error cargando dashboard: $e',
      );

      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error cargando dashboard: $e',
          ),
        ),
      );
    }
  }

  // =========================================================
  // ROL
  // =========================================================

  String _nombreRol(
    String? rol,
  ) {
    switch (rol) {
      case 'admin':
        return 'Administrador';

      case 'inventario':
        return 'Inventario';

      case 'compras_finanzas':
        return 'Compras y Finanzas';

      case 'ventas':
        return 'Ventas';

      default:
        return 'Sin rol';
    }
  }

  // =========================================================
  // CERRAR SESIÓN
  // =========================================================

  Future<void> _cerrarSesion() async {
    try {
      await _authService.cerrarSesion();
    } catch (e) {
      debugPrint(
        'Error cerrando sesión: $e',
      );
    }
  }

  // =========================================================
  // NAVEGACIÓN
  // =========================================================

  void _abrirInventario() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const InventarioScreen(),
      ),
    ).then(
      (_) => _cargarDashboard(),
    );
  }

  void _abrirCompras() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const ComprasScreen(),
      ),
    ).then(
      (_) => _cargarDashboard(),
    );
  }

  void _abrirFinanzas() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const FinanzasScreen(),
      ),
    ).then(
      (_) => _cargarDashboard(),
    );
  }

  void _abrirVentas() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const VentasScreen(),
      ),
    ).then(
      (_) => _cargarDashboard(),
    );
  }

  void _abrirClientes() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const ClientesScreen(),
      ),
    ).then(
      (_) => _cargarDashboard(),
    );
  }

  void _abrirUsuarios() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const UsuariosScreen(),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_cargando) {
      return const Scaffold(
        body: Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pokémon ERP',
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed:
                _cargarDashboard,
            icon: const Icon(
              Icons.refresh,
            ),
          ),
          IconButton(
            tooltip:
                'Cerrar sesión',
            onPressed:
                _cerrarSesion,
            icon: const Icon(
              Icons.logout,
            ),
          ),
        ],
      ),

      drawer: _crearMenu(),

      body: RefreshIndicator(
        onRefresh:
            _cargarDashboard,

        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),

          padding:
              const EdgeInsets.all(16),

          children: [
            _cabecera(),

            const SizedBox(
              height: 22,
            ),

            if (_resumen != null)
              _estadisticas(),

            const SizedBox(
              height: 25,
            ),

            if (_rol == 'admin' ||
                _rol == 'ventas' ||
                _rol ==
                    'compras_finanzas')
              _graficaVentas(),

            const SizedBox(
              height: 25,
            ),

            if (_resumen != null)
              _alertas(),

            const SizedBox(
              height: 25,
            ),

            const Text(
              'Accesos rápidos',
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            LayoutBuilder(
              builder: (
                context,
                constraints,
              ) {
                return GridView.count(
                  shrinkWrap: true,

                  physics:
                      const NeverScrollableScrollPhysics(),

                  crossAxisCount:
                      _columnas(
                    constraints.maxWidth,
                  ),

                  crossAxisSpacing:
                      12,

                  mainAxisSpacing:
                      12,

                  // IMPORTANTE:
                  // menor valor = tarjetas más altas
                  childAspectRatio:
                      constraints.maxWidth <
                              450
                          ? 0.88
                          : 1.05,

                  children:
                      _crearTarjetas(),
                );
              },
            ),

            const SizedBox(
              height: 30,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // CABECERA
  // =========================================================

  Widget _cabecera() {
    final fecha = DateFormat(
      'dd/MM/yyyy',
    ).format(
      DateTime.now(),
    );

    return Card(
      child: Padding(
        padding:
            const EdgeInsets.all(18),

        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              child: Icon(
                Icons.catching_pokemon,
                size: 33,
              ),
            ),

            const SizedBox(
              width: 15,
            ),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    _nombre != null &&
                            _nombre!
                                .trim()
                                .isNotEmpty
                        ? 'Hola, $_nombre'
                        : 'Bienvenido',
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style:
                        const TextStyle(
                      fontSize: 23,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 4,
                  ),

                  Text(
                    _nombreRol(_rol),
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                  ),

                  Text(
                    fecha,
                    style:
                        const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // ESTADÍSTICAS
  // =========================================================

  Widget _estadisticas() {
    final resumen =
        _resumen!;

    final tarjetas =
        <Widget>[];

    if (_rol == 'admin' ||
        _rol == 'ventas') {
      tarjetas.add(
        _statCard(
          titulo:
              'Ventas hoy',
          valor:
              '\$${resumen.ventasHoy.toStringAsFixed(2)}',
          icono:
              Icons.today,
        ),
      );

      tarjetas.add(
        _statCard(
          titulo:
              'Ventas del mes',
          valor:
              '\$${resumen.ventasMes.toStringAsFixed(2)}',
          icono:
              Icons.point_of_sale,
        ),
      );
    }

    if (_rol == 'admin' ||
        _rol ==
            'compras_finanzas') {
      tarjetas.add(
        _statCard(
          titulo:
              'Utilidad',
          valor:
              '\$${resumen.utilidadMes.toStringAsFixed(2)}',
          icono:
              Icons.account_balance_wallet,
        ),
      );

      tarjetas.add(
        _statCard(
          titulo:
              'Compras pendientes',
          valor:
              '${resumen.comprasPendientes}',
          icono:
              Icons.schedule,
        ),
      );
    }

    if (_rol == 'admin' ||
        _rol == 'inventario') {
      tarjetas.add(
        _statCard(
          titulo:
              'Productos',
          valor:
              '${resumen.productos}',
          icono:
              Icons.inventory_2,
        ),
      );

      tarjetas.add(
        _statCard(
          titulo:
              'Stock bajo',
          valor:
              '${resumen.stockBajo}',
          icono:
              Icons.warning_amber,
        ),
      );
    }

    if (_rol == 'admin' ||
        _rol == 'ventas') {
      tarjetas.add(
        _statCard(
          titulo:
              'Clientes',
          valor:
              '${resumen.clientes}',
          icono:
              Icons.people,
        ),
      );
    }

    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        return GridView.count(
          shrinkWrap: true,

          physics:
              const NeverScrollableScrollPhysics(),

          crossAxisCount:
              _columnasEstadisticas(
            constraints.maxWidth,
          ),

          crossAxisSpacing:
              10,

          mainAxisSpacing:
              10,

          // Más altura que antes.
          childAspectRatio:
              constraints.maxWidth <
                      450
                  ? 1.05
                  : 1.30,

          children:
              tarjetas,
        );
      },
    );
  }

  Widget _statCard({
    required String titulo,
    required String valor,
    required IconData icono,
  }) {
    return Card(
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 12,
        ),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Icon(
              icono,
              size: 27,
            ),

            const SizedBox(
              height: 6,
            ),

            Flexible(
              child: FittedBox(
                fit:
                    BoxFit.scaleDown,
                child: Text(
                  valor,
                  maxLines: 1,
                  style:
                      const TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 4,
            ),

            Flexible(
              child: Text(
                titulo,
                maxLines: 2,
                overflow:
                    TextOverflow.ellipsis,
                textAlign:
                    TextAlign.center,
                style:
                    const TextStyle(
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // GRÁFICA
  // =========================================================

  Widget _graficaVentas() {
    return Card(
      child: Padding(
        padding:
            const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            const Text(
              'Ventas últimos 7 días',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            SizedBox(
              height: 250,

              child:
                  _ventas7Dias.isEmpty
                      ? const Center(
                          child: Text(
                            'Sin datos de ventas',
                          ),
                        )
                      : BarChart(
                          BarChartData(
                            alignment:
                                BarChartAlignment
                                    .spaceAround,

                            maxY:
                                _maxVenta(),

                            minY: 0,

                            borderData:
                                FlBorderData(
                              show: false,
                            ),

                            gridData:
                                const FlGridData(
                              show: true,
                              drawVerticalLine:
                                  false,
                            ),

                            titlesData:
                                FlTitlesData(
                              topTitles:
                                  const AxisTitles(
                                sideTitles:
                                    SideTitles(
                                  showTitles:
                                      false,
                                ),
                              ),

                              rightTitles:
                                  const AxisTitles(
                                sideTitles:
                                    SideTitles(
                                  showTitles:
                                      false,
                                ),
                              ),

                              leftTitles:
                                  const AxisTitles(
                                sideTitles:
                                    SideTitles(
                                  showTitles:
                                      true,
                                  reservedSize:
                                      45,
                                ),
                              ),

                              bottomTitles:
                                  AxisTitles(
                                sideTitles:
                                    SideTitles(
                                  showTitles:
                                      true,

                                  getTitlesWidget:
                                      (
                                    value,
                                    meta,
                                  ) {
                                    final index =
                                        value.toInt();

                                    if (index <
                                            0 ||
                                        index >=
                                            _ventas7Dias
                                                .length) {
                                      return const SizedBox();
                                    }

                                    final fecha =
                                        _ventas7Dias[
                                                index]
                                            .fecha;

                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(
                                        top: 8,
                                      ),

                                      child: Text(
                                        DateFormat(
                                          'dd/MM',
                                        ).format(
                                          fecha,
                                        ),
                                        style:
                                            const TextStyle(
                                          fontSize: 10,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                            barGroups:
                                List.generate(
                              _ventas7Dias
                                  .length,
                              (
                                index,
                              ) {
                                final venta =
                                    _ventas7Dias[
                                        index];

                                return BarChartGroupData(
                                  x: index,

                                  barRods: [
                                    BarChartRodData(
                                      toY:
                                          venta.total,

                                      width: 16,

                                      borderRadius:
                                          BorderRadius.circular(
                                        4,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  double _maxVenta() {
    if (_ventas7Dias.isEmpty) {
      return 100;
    }

    double max = 0;

    for (final venta
        in _ventas7Dias) {
      if (venta.total > max) {
        max = venta.total;
      }
    }

    if (max <= 0) {
      return 100;
    }

    return max * 1.25;
  }

  // =========================================================
  // ALERTAS
  // =========================================================

  Widget _alertas() {
    final resumen =
        _resumen!;

    final alertas =
        <Widget>[];

    if ((_rol == 'admin' ||
            _rol == 'inventario') &&
        resumen.stockBajo > 0) {
      alertas.add(
        _alertaCard(
          icono:
              Icons.warning_amber,
          titulo:
              'Stock bajo',
          descripcion:
              '${resumen.stockBajo} productos necesitan reposición.',
          onTap:
              _abrirInventario,
        ),
      );
    }

    if ((_rol == 'admin' ||
            _rol ==
                'compras_finanzas') &&
        resumen.comprasPendientes >
            0) {
      alertas.add(
        _alertaCard(
          icono:
              Icons.local_shipping_outlined,
          titulo:
              'Compras pendientes',
          descripcion:
              '${resumen.comprasPendientes} compras están pendientes de recibir.',
          onTap:
              _abrirCompras,
        ),
      );
    }

    if (alertas.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Alertas',
          style: TextStyle(
            fontSize: 22,
            fontWeight:
                FontWeight.bold,
          ),
        ),

        const SizedBox(
          height: 10,
        ),

        ...alertas,
      ],
    );
  }

  Widget _alertaCard({
    required IconData icono,
    required String titulo,
    required String descripcion,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading:
            CircleAvatar(
          child:
              Icon(icono),
        ),

        title: Text(
          titulo,
          style:
              const TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),

        subtitle:
            Text(
          descripcion,
        ),

        trailing:
            const Icon(
          Icons.chevron_right,
        ),

        onTap: onTap,
      ),
    );
  }

  // =========================================================
  // DRAWER
  // =========================================================

  Widget _crearMenu() {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding:
              EdgeInsets.zero,

          children: [
            Container(
              padding:
                  const EdgeInsets.all(
                20,
              ),

              color:
                  Colors.red,

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  const Icon(
                    Icons.catching_pokemon,
                    size: 50,
                    color:
                        Colors.white,
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  const Text(
                    'Pokémon ERP',
                    style:
                        TextStyle(
                      color:
                          Colors.white,
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 5,
                  ),

                  Text(
                    _nombre ?? '',
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style:
                        const TextStyle(
                      color:
                          Colors.white,
                    ),
                  ),

                  Text(
                    _nombreRol(_rol),
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style:
                        const TextStyle(
                      color:
                          Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            ListTile(
              leading:
                  const Icon(
                Icons.dashboard,
              ),
              title:
                  const Text(
                'Dashboard',
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            if (_rol == 'admin' ||
                _rol ==
                    'inventario')
              ListTile(
                leading:
                    const Icon(
                  Icons.inventory_2,
                ),
                title:
                    const Text(
                  'Inventario',
                ),
                onTap: () {
                  Navigator.pop(
                    context,
                  );
                  _abrirInventario();
                },
              ),

            if (_rol == 'admin' ||
                _rol ==
                    'compras_finanzas')
              ListTile(
                leading:
                    const Icon(
                  Icons.shopping_cart,
                ),
                title:
                    const Text(
                  'Compras',
                ),
                onTap: () {
                  Navigator.pop(
                    context,
                  );
                  _abrirCompras();
                },
              ),

            if (_rol == 'admin' ||
                _rol ==
                    'compras_finanzas')
              ListTile(
                leading:
                    const Icon(
                  Icons.account_balance,
                ),
                title:
                    const Text(
                  'Finanzas',
                ),
                onTap: () {
                  Navigator.pop(
                    context,
                  );
                  _abrirFinanzas();
                },
              ),

            if (_rol == 'admin' ||
                _rol == 'ventas')
              ListTile(
                leading:
                    const Icon(
                  Icons.point_of_sale,
                ),
                title:
                    const Text(
                  'Ventas',
                ),
                onTap: () {
                  Navigator.pop(
                    context,
                  );
                  _abrirVentas();
                },
              ),

            if (_rol == 'admin' ||
                _rol == 'ventas')
              ListTile(
                leading:
                    const Icon(
                  Icons.people,
                ),
                title:
                    const Text(
                  'Clientes',
                ),
                onTap: () {
                  Navigator.pop(
                    context,
                  );
                  _abrirClientes();
                },
              ),

            if (_rol == 'admin')
              ListTile(
                leading:
                    const Icon(
                  Icons.manage_accounts,
                ),
                title:
                    const Text(
                  'Usuarios',
                ),
                onTap: () {
                  Navigator.pop(
                    context,
                  );
                  _abrirUsuarios();
                },
              ),

            const Divider(),

            ListTile(
              leading:
                  const Icon(
                Icons.logout,
              ),
              title:
                  const Text(
                'Cerrar sesión',
              ),
              onTap:
                  _cerrarSesion,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // ACCESOS RÁPIDOS
  // =========================================================

  List<Widget> _crearTarjetas() {
    final tarjetas =
        <Widget>[];

    if (_rol == 'admin' ||
        _rol == 'inventario') {
      tarjetas.add(
        _modulo(
          Icons.inventory_2,
          'Inventario',
          'Productos y stock',
          _abrirInventario,
        ),
      );
    }

    if (_rol == 'admin' ||
        _rol ==
            'compras_finanzas') {
      tarjetas.add(
        _modulo(
          Icons.shopping_cart,
          'Compras',
          'Compras y proveedores',
          _abrirCompras,
        ),
      );

      tarjetas.add(
        _modulo(
          Icons.account_balance,
          'Finanzas',
          'Ingresos y egresos',
          _abrirFinanzas,
        ),
      );
    }

    if (_rol == 'admin' ||
        _rol == 'ventas') {
      tarjetas.add(
        _modulo(
          Icons.point_of_sale,
          'Ventas',
          'POS e historial',
          _abrirVentas,
        ),
      );

      tarjetas.add(
        _modulo(
          Icons.people,
          'Clientes',
          'Administrar clientes',
          _abrirClientes,
        ),
      );
    }

    if (_rol == 'admin') {
      tarjetas.add(
        _modulo(
          Icons.manage_accounts,
          'Usuarios',
          'Roles y empleados',
          _abrirUsuarios,
        ),
      );
    }

    return tarjetas;
  }

  Widget _modulo(
    IconData icono,
    String titulo,
    String descripcion,
    VoidCallback onTap,
  ) {
    return Card(
      clipBehavior:
          Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),

          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [
              Icon(
                icono,
                size: 34,
                color:
                    Colors.red,
              ),

              const SizedBox(
                height: 7,
              ),

              FittedBox(
                fit:
                    BoxFit.scaleDown,

                child: Text(
                  titulo,
                  maxLines: 1,
                  style:
                      const TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(
                height: 4,
              ),

              Flexible(
                child: Text(
                  descripcion,
                  textAlign:
                      TextAlign.center,
                  maxLines: 2,
                  overflow:
                      TextOverflow.ellipsis,
                  style:
                      const TextStyle(
                    color:
                        Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // RESPONSIVE
  // =========================================================

  int _columnas(
    double ancho,
  ) {
    if (ancho >= 1000) {
      return 4;
    }

    if (ancho >= 650) {
      return 3;
    }

    return 2;
  }

  int _columnasEstadisticas(
    double ancho,
  ) {
    if (ancho >= 1000) {
      return 4;
    }

    if (ancho >= 650) {
      return 3;
    }

    return 2;
  }
}