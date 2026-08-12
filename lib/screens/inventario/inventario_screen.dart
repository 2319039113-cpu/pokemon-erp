import 'package:flutter/material.dart';

import '../../models/producto.dart';
import '../../services/inventario_service.dart';

import 'categorias_screen.dart';
import 'historial_inventario_screen.dart';
import 'movimiento_inventario_screen.dart';
import 'producto_form_screen.dart';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({super.key});

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  final InventarioService _service = InventarioService();

  final TextEditingController _buscarController = TextEditingController();

  List<Producto> _productos = [];
  List<Producto> _filtrados = [];

  bool _cargando = true;

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    _buscarController.addListener(_filtrar);

    _cargarProductos();
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void dispose() {
    _buscarController.removeListener(_filtrar);
    _buscarController.dispose();

    super.dispose();
  }

  // =========================================================
  // ESTADÍSTICAS
  // =========================================================

  int get _productosActivos {
    return _productos.where((producto) => producto.activo).length;
  }

  int get _stockTotal {
    return _productos
        .where((producto) => producto.activo)
        .fold(
          0,
          (total, producto) => total + producto.stock,
        );
  }

  int get _productosStockBajo {
    return _productos
        .where(
          (producto) =>
              producto.activo &&
              producto.stockBajo,
        )
        .length;
  }

  double get _valorInventarioCompra {
    return _productos
        .where((producto) => producto.activo)
        .fold(
          0,
          (total, producto) =>
              total +
              (producto.precioCompra * producto.stock),
        );
  }

  double get _valorInventarioVenta {
    return _productos
        .where((producto) => producto.activo)
        .fold(
          0,
          (total, producto) =>
              total +
              (producto.precioVenta * producto.stock),
        );
  }

  // =========================================================
  // CARGAR PRODUCTOS
  // =========================================================

  Future<void> _cargarProductos() async {
    if (mounted) {
      setState(() {
        _cargando = true;
      });
    }

    try {
      final data = await _service.obtenerProductos();

      final productos = data
          .map(
            (item) => Producto.fromMap(item),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        _productos = productos;
      });

      _filtrar();
    } catch (e) {
      _mostrarMensaje(
        'Error cargando productos: $e',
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
  // FILTRAR PRODUCTOS
  // =========================================================

  void _filtrar() {
    if (!mounted) return;

    final texto = _buscarController.text
        .trim()
        .toLowerCase();

    final resultados = _productos.where((producto) {
      if (texto.isEmpty) {
        return true;
      }

      final nombre = producto.nombre.toLowerCase();
      final codigo = producto.codigo.toLowerCase();

      final categoria =
          (producto.categoria ?? '').toLowerCase();

      final descripcion =
          (producto.descripcion ?? '').toLowerCase();

      return nombre.contains(texto) ||
          codigo.contains(texto) ||
          categoria.contains(texto) ||
          descripcion.contains(texto);
    }).toList();

    setState(() {
      _filtrados = resultados;
    });
  }

  // =========================================================
  // CREAR PRODUCTO
  // =========================================================

  Future<void> _crearProducto() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductoFormScreen(),
      ),
    );

    if (resultado == true) {
      await _cargarProductos();
    }
  }

  // =========================================================
  // EDITAR PRODUCTO
  // =========================================================

  Future<void> _editarProducto(
    Producto producto,
  ) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductoFormScreen(
          producto: producto,
        ),
      ),
    );

    if (resultado == true) {
      await _cargarProductos();
    }
  }

  // =========================================================
  // MOVIMIENTO
  // =========================================================

  Future<void> _abrirMovimiento(
    Producto producto,
  ) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MovimientoInventarioScreen(
          producto: producto,
        ),
      ),
    );

    if (resultado == true) {
      await _cargarProductos();
    }
  }

  // =========================================================
  // CATEGORÍAS
  // =========================================================

  Future<void> _abrirCategorias() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CategoriasScreen(),
      ),
    );

    await _cargarProductos();
  }

  // =========================================================
  // HISTORIAL
  // =========================================================

  Future<void> _abrirHistorial() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const HistorialInventarioScreen(),
      ),
    );
  }

  // =========================================================
  // CAMBIAR ESTADO PRODUCTO
  // =========================================================

  Future<void> _cambiarEstadoProducto(
    Producto producto,
  ) async {
    try {
      final nuevoEstado = !producto.activo;

      await _service.cambiarEstadoProducto(
        producto.id,
        nuevoEstado,
      );

      _mostrarMensaje(
        nuevoEstado
            ? 'Producto activado.'
            : 'Producto desactivado.',
      );

      await _cargarProductos();
    } catch (e) {
      _mostrarMensaje(
        'No se pudo cambiar el estado: $e',
      );
    }
  }

  // =========================================================
  // CONFIRMAR CAMBIO DE ESTADO
  // =========================================================

  Future<void> _confirmarCambioEstado(
    Producto producto,
  ) async {
    final respuesta = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            producto.activo
                ? 'Desactivar producto'
                : 'Activar producto',
          ),
          content: Text(
            producto.activo
                ? '¿Deseas desactivar "${producto.nombre}"?'
                : '¿Deseas activar "${producto.nombre}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancelar',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: Text(
                producto.activo
                    ? 'Desactivar'
                    : 'Activar',
              ),
            ),
          ],
        );
      },
    );

    if (respuesta == true) {
      await _cambiarEstadoProducto(
        producto,
      );
    }
  }

  // =========================================================
  // MENSAJES
  // =========================================================

  void _mostrarMensaje(
    String mensaje,
  ) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Inventario',
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed:
                _cargando ? null : _cargarProductos,
            icon: const Icon(
              Icons.refresh,
            ),
          ),

          IconButton(
            tooltip: 'Categorías',
            onPressed: _abrirCategorias,
            icon: const Icon(
              Icons.category_outlined,
            ),
          ),

          IconButton(
            tooltip: 'Historial',
            onPressed: _abrirHistorial,
            icon: const Icon(
              Icons.history,
            ),
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _crearProducto,
        icon: const Icon(
          Icons.add,
        ),
        label: const Text(
          'Producto',
        ),
      ),

      body: RefreshIndicator(
        onRefresh: _cargarProductos,

        child: ListView(
          physics:
              const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),

          children: [
            // =================================================
            // ESTADÍSTICAS
            // =================================================

            _crearEstadisticas(),

            const SizedBox(
              height: 24,
            ),

            // =================================================
            // BÚSQUEDA
            // =================================================

            TextField(
              controller: _buscarController,
              decoration: InputDecoration(
                labelText:
                    'Buscar producto',
                hintText:
                    'Nombre, código, categoría...',
                prefixIcon:
                    const Icon(Icons.search),

                suffixIcon:
                    _buscarController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                            ),
                            onPressed: () {
                              _buscarController.clear();
                            },
                          )
                        : null,

                border:
                    const OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            // =================================================
            // CONTADOR
            // =================================================

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Productos (${_filtrados.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                if (_productosStockBajo > 0)
                  Chip(
                    avatar: const Icon(
                      Icons.warning_amber,
                      size: 18,
                    ),
                    label: Text(
                      '$_productosStockBajo con stock bajo',
                    ),
                  ),
              ],
            ),

            const SizedBox(
              height: 12,
            ),

            // =================================================
            // CARGANDO
            // =================================================

            if (_cargando)
              const Padding(
                padding:
                    EdgeInsets.symmetric(
                  vertical: 80,
                ),
                child: Center(
                  child:
                      CircularProgressIndicator(),
                ),
              )

            // =================================================
            // SIN PRODUCTOS
            // =================================================

            else if (_filtrados.isEmpty)
              _sinProductos()

            // =================================================
            // PRODUCTOS
            // =================================================

            else
              ..._filtrados.map(
                (producto) =>
                    _productoCard(producto),
              ),

            const SizedBox(
              height: 100,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // ESTADÍSTICAS
  // =========================================================

  Widget _crearEstadisticas() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _resumenCard(
                titulo: 'Productos',
                valor:
                    '$_productosActivos',
                icono:
                    Icons.inventory_2_outlined,
              ),
            ),

            const SizedBox(
              width: 10,
            ),

            Expanded(
              child: _resumenCard(
                titulo: 'Unidades',
                valor:
                    '$_stockTotal',
                icono:
                    Icons.widgets_outlined,
              ),
            ),

            const SizedBox(
              width: 10,
            ),

            Expanded(
              child: _resumenCard(
                titulo: 'Stock bajo',
                valor:
                    '$_productosStockBajo',
                icono:
                    Icons.warning_amber_outlined,
              ),
            ),
          ],
        ),

        const SizedBox(
          height: 10,
        ),

        Row(
          children: [
            Expanded(
              child: _resumenCard(
                titulo:
                    'Valor compra',
                valor:
                    '\$${_valorInventarioCompra.toStringAsFixed(2)}',
                icono:
                    Icons.shopping_cart_outlined,
              ),
            ),

            const SizedBox(
              width: 10,
            ),

            Expanded(
              child: _resumenCard(
                titulo:
                    'Valor venta',
                valor:
                    '\$${_valorInventarioVenta.toStringAsFixed(2)}',
                icono:
                    Icons.attach_money,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================
  // TARJETA ESTADÍSTICA
  // =========================================================

  Widget _resumenCard({
    required String titulo,
    required String valor,
    required IconData icono,
  }) {
    return Card(
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 18,
        ),
        child: Column(
          children: [
            Icon(
              icono,
              size: 30,
            ),

            const SizedBox(
              height: 8,
            ),

            FittedBox(
              fit: BoxFit.scaleDown,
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

            const SizedBox(
              height: 4,
            ),

            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                titulo,
                textAlign:
                    TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // PRODUCTO
  // =========================================================

  Widget _productoCard(
    Producto producto,
  ) {
    final stockBajo =
        producto.stockBajo &&
            producto.activo;

    return Card(
      margin:
          const EdgeInsets.only(
        bottom: 12,
      ),

      child: InkWell(
        borderRadius:
            BorderRadius.circular(12),

        onTap: () {
          _abrirMovimiento(
            producto,
          );
        },

        child: Padding(
          padding:
              const EdgeInsets.all(14),

          child: Row(
            children: [
              // =============================================
              // IMAGEN / AVATAR
              // =============================================

              _imagenProducto(
                producto,
              ),

              const SizedBox(
                width: 15,
              ),

              // =============================================
              // INFORMACIÓN
              // =============================================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            producto.nombre,
                            style:
                                const TextStyle(
                              fontSize: 17,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),

                        if (!producto.activo)
                          const Chip(
                            label: Text(
                              'Inactivo',
                            ),
                            visualDensity:
                                VisualDensity.compact,
                          ),
                      ],
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    Text(
                      producto.codigo,
                      style:
                          const TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    if (producto.categoria != null)
                      Padding(
                        padding:
                            const EdgeInsets.only(
                          top: 3,
                        ),
                        child: Text(
                          producto.categoria!,
                          style:
                              const TextStyle(
                            fontSize: 13,
                          ),
                        ),
                      ),

                    const SizedBox(
                      height: 8,
                    ),

                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2,
                          size: 18,
                          color: stockBajo
                              ? Colors.red
                              : null,
                        ),

                        const SizedBox(
                          width: 5,
                        ),

                        Text(
                          'Stock: ${producto.stock}',
                          style:
                              TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            color: stockBajo
                                ? Colors.red
                                : null,
                          ),
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        if (stockBajo)
                          const Icon(
                            Icons.warning_amber,
                            color: Colors.red,
                            size: 18,
                          ),
                      ],
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      'Mínimo: ${producto.stockMinimo}',
                      style:
                          const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    Row(
                      children: [
                        Text(
                          '\$${producto.precioVenta.toStringAsFixed(2)}',
                          style:
                              const TextStyle(
                            fontSize: 17,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        Text(
                          'Compra: \$${producto.precioCompra.toStringAsFixed(2)}',
                          style:
                              const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // =============================================
              // MENÚ
              // =============================================

              PopupMenuButton<String>(
                onSelected: (
                  value,
                ) {
                  switch (value) {
                    case 'movimiento':
                      _abrirMovimiento(
                        producto,
                      );
                      break;

                    case 'editar':
                      _editarProducto(
                        producto,
                      );
                      break;

                    case 'estado':
                      _confirmarCambioEstado(
                        producto,
                      );
                      break;
                  }
                },

                itemBuilder:
                    (context) => [
                  const PopupMenuItem(
                    value:
                        'movimiento',
                    child: Row(
                      children: [
                        Icon(
                          Icons.swap_vert,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Text(
                          'Movimiento',
                        ),
                      ],
                    ),
                  ),

                  const PopupMenuItem(
                    value: 'editar',
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Text(
                          'Editar',
                        ),
                      ],
                    ),
                  ),

                  PopupMenuItem(
                    value: 'estado',
                    child: Row(
                      children: [
                        Icon(
                          producto.activo
                              ? Icons.block
                              : Icons.check_circle_outline,
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        Text(
                          producto.activo
                              ? 'Desactivar'
                              : 'Activar',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // IMAGEN PRODUCTO
  // =========================================================

  Widget _imagenProducto(
    Producto producto,
  ) {
    final url =
        producto.imagenUrl;

    if (url == null ||
        url.trim().isEmpty) {
      return CircleAvatar(
        radius: 30,
        child: Text(
          producto.nombre.isNotEmpty
              ? producto.nombre[0]
                  .toUpperCase()
              : '?',
          style:
              const TextStyle(
            fontSize: 20,
            fontWeight:
                FontWeight.bold,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius:
          BorderRadius.circular(12),
      child: Image.network(
        url,
        width: 65,
        height: 65,
        fit: BoxFit.cover,

        errorBuilder:
            (
          context,
          error,
          stackTrace,
        ) {
          return Container(
            width: 65,
            height: 65,
            alignment:
                Alignment.center,
            decoration:
                BoxDecoration(
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
            ),
            child:
                const Icon(
              Icons.image_not_supported,
            ),
          );
        },
      ),
    );
  }

  // =========================================================
  // SIN PRODUCTOS
  // =========================================================

  Widget _sinProductos() {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 70,
      ),

      child: Column(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: Colors.grey,
          ),

          const SizedBox(
            height: 20,
          ),

          const Text(
            'No se encontraron productos',
            style:
                TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            _buscarController.text.isEmpty
                ? 'Agrega tu primer producto al inventario.'
                : 'Prueba con otra búsqueda.',
            textAlign:
                TextAlign.center,
            style:
                const TextStyle(
              color: Colors.grey,
            ),
          ),

          const SizedBox(
            height: 20,
          ),

          if (_buscarController.text.isEmpty)
            FilledButton.icon(
              onPressed:
                  _crearProducto,
              icon:
                  const Icon(
                Icons.add,
              ),
              label:
                  const Text(
                'Crear producto',
              ),
            ),
        ],
      ),
    );
  }
}