import 'package:supabase_flutter/supabase_flutter.dart';

class InventarioService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // =====================================================
  // PRODUCTOS
  // =====================================================

  Future<List<Map<String, dynamic>>> obtenerProductos() async {
    final response = await _supabase
        .from('productos')
        .select('''
          id,
          codigo,
          nombre,
          descripcion,
          categoria_id,
          precio_compra,
          precio_venta,
          stock_minimo,
          imagen_url,
          activo,
          categorias (
            id,
            nombre
          ),
          inventario (
            stock
          )
        ''')
        .order('nombre');

    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> obtenerProductosStockBajo() async {
    final productos = await obtenerProductos();

    return productos.where((producto) {
      final inventario = producto['inventario'];

      int stock = 0;

      if (inventario is List && inventario.isNotEmpty) {
        stock = inventario.first['stock'] ?? 0;
      } else if (inventario is Map) {
        stock = inventario['stock'] ?? 0;
      }

      final stockMinimo = producto['stock_minimo'] ?? 0;
      final activo = producto['activo'] ?? true;

      return activo && stock <= stockMinimo;
    }).toList();
  }

  // =====================================================
  // CATEGORÍAS
  // =====================================================

  Future<List<Map<String, dynamic>>> obtenerCategorias() async {
    final response = await _supabase
        .from('categorias')
        .select()
        .eq('activo', true)
        .order('nombre');

    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> crearCategoria({
    required String nombre,
    String? descripcion,
  }) async {
    final response = await _supabase
        .from('categorias')
        .insert({
          'nombre': nombre.trim(),
          'descripcion': descripcion?.trim(),
        })
        .select()
        .single();

    return response;
  }

  Future<void> editarCategoria({
    required int id,
    required String nombre,
    String? descripcion,
  }) async {
    await _supabase
        .from('categorias')
        .update({
          'nombre': nombre.trim(),
          'descripcion': descripcion?.trim(),
        })
        .eq('id', id);
  }

  Future<void> cambiarEstadoCategoria(
    int id,
    bool activo,
  ) async {
    await _supabase
        .from('categorias')
        .update({
          'activo': activo,
        })
        .eq('id', id);
  }

  // =====================================================
  // CREAR PRODUCTO
  // =====================================================

  Future<void> crearProducto({
    required String codigo,
    required String nombre,
    String? descripcion,
    int? categoriaId,
    required double precioCompra,
    required double precioVenta,
    required int stockMinimo,
    String? imagenUrl,
  }) async {
    await _supabase.from('productos').insert({
      'codigo': codigo.trim(),
      'nombre': nombre.trim(),
      'descripcion': descripcion?.trim(),
      'categoria_id': categoriaId,
      'precio_compra': precioCompra,
      'precio_venta': precioVenta,
      'stock_minimo': stockMinimo,
      'imagen_url': imagenUrl?.trim(),
    });
  }

  // =====================================================
  // EDITAR PRODUCTO
  // =====================================================

  Future<void> editarProducto({
    required int id,
    required String codigo,
    required String nombre,
    String? descripcion,
    int? categoriaId,
    required double precioCompra,
    required double precioVenta,
    required int stockMinimo,
    String? imagenUrl,
  }) async {
    await _supabase
        .from('productos')
        .update({
          'codigo': codigo.trim(),
          'nombre': nombre.trim(),
          'descripcion': descripcion?.trim(),
          'categoria_id': categoriaId,
          'precio_compra': precioCompra,
          'precio_venta': precioVenta,
          'stock_minimo': stockMinimo,
          'imagen_url': imagenUrl?.trim(),
          'actualizado_en': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> cambiarEstadoProducto(
    int id,
    bool activo,
  ) async {
    await _supabase
        .from('productos')
        .update({
          'activo': activo,
        })
        .eq('id', id);
  }

  // =====================================================
  // MOVIMIENTO DE INVENTARIO
  // =====================================================

  Future<void> registrarMovimiento({
    required int productoId,
    required String tipo,
    required int cantidad,
    String? motivo,
  }) async {
    await _supabase.rpc(
      'registrar_movimiento_inventario',
      params: {
        'p_producto_id': productoId,
        'p_tipo': tipo,
        'p_cantidad': cantidad,
        'p_motivo': motivo?.trim(),
      },
    );
  }

  // =====================================================
  // HISTORIAL GENERAL
  // =====================================================

  Future<List<Map<String, dynamic>>> obtenerTodosMovimientos() async {
    final response = await _supabase
        .from('movimientos_inventario')
        .select('''
          id,
          producto_id,
          usuario_id,
          tipo,
          cantidad,
          stock_anterior,
          stock_nuevo,
          motivo,
          creado_en,
          productos (
            id,
            codigo,
            nombre
          ),
          profiles (
            nombre,
            apellido
          )
        ''')
        .order(
          'creado_en',
          ascending: false,
        );

    return List<Map<String, dynamic>>.from(response);
  }

  // =====================================================
  // HISTORIAL POR PRODUCTO
  // =====================================================

  Future<List<Map<String, dynamic>>> obtenerMovimientos(
    int productoId,
  ) async {
    final response = await _supabase
        .from('movimientos_inventario')
        .select('''
          id,
          producto_id,
          usuario_id,
          tipo,
          cantidad,
          stock_anterior,
          stock_nuevo,
          motivo,
          creado_en,
          profiles (
            nombre,
            apellido
          )
        ''')
        .eq('producto_id', productoId)
        .order(
          'creado_en',
          ascending: false,
        );

    return List<Map<String, dynamic>>.from(response);
  }

  // =====================================================
  // ESTADÍSTICAS
  // =====================================================

  Future<Map<String, dynamic>> obtenerResumen() async {
    final productos = await obtenerProductos();

    int productosActivos = 0;
    int stockTotal = 0;
    int stockBajo = 0;

    double valorCompra = 0;
    double valorVenta = 0;

    for (final producto in productos) {
      final activo = producto['activo'] ?? true;

      if (!activo) {
        continue;
      }

      productosActivos++;

      final inventario = producto['inventario'];

      int stock = 0;

      if (inventario is List && inventario.isNotEmpty) {
        stock = inventario.first['stock'] ?? 0;
      } else if (inventario is Map) {
        stock = inventario['stock'] ?? 0;
      }

      final stockMinimo = producto['stock_minimo'] ?? 0;

      final precioCompra =
          (producto['precio_compra'] ?? 0).toDouble();

      final precioVenta =
          (producto['precio_venta'] ?? 0).toDouble();

      stockTotal += stock;

      valorCompra += stock * precioCompra;
      valorVenta += stock * precioVenta;

      if (stock <= stockMinimo) {
        stockBajo++;
      }
    }

    return {
      'productos': productosActivos,
      'stock_total': stockTotal,
      'stock_bajo': stockBajo,
      'valor_compra': valorCompra,
      'valor_venta': valorVenta,
    };
  }
}