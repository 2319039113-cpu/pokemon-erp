import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/item_venta.dart';

class VentaService {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  // =====================================================
  // CLIENTES
  // =====================================================

  Future<List<Map<String, dynamic>>>
      obtenerClientes() async {
    final response = await _supabase
        .from('clientes')
        .select()
        .order('nombre');

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  Future<List<Map<String, dynamic>>>
      obtenerClientesActivos() async {
    final response = await _supabase
        .from('clientes')
        .select()
        .eq('activo', true)
        .order('nombre');

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  Future<void> crearCliente({
    required String nombre,
    String? apellido,
    String? telefono,
    String? email,
    String? direccion,
  }) async {
    await _supabase
        .from('clientes')
        .insert({
          'nombre': nombre.trim(),
          'apellido': apellido?.trim(),
          'telefono': telefono?.trim(),
          'email': email?.trim(),
          'direccion': direccion?.trim(),
          'activo': true,
        });
  }

  Future<void> editarCliente({
    required int id,
    required String nombre,
    String? apellido,
    String? telefono,
    String? email,
    String? direccion,
  }) async {
    await _supabase
        .from('clientes')
        .update({
          'nombre': nombre.trim(),
          'apellido': apellido?.trim(),
          'telefono': telefono?.trim(),
          'email': email?.trim(),
          'direccion': direccion?.trim(),
          'actualizado_en':
              DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> cambiarEstadoCliente({
    required int id,
    required bool activo,
  }) async {
    await _supabase
        .from('clientes')
        .update({
          'activo': activo,
        })
        .eq('id', id);
  }

  // =====================================================
  // PRODUCTOS PARA VENTA
  // =====================================================

  Future<List<Map<String, dynamic>>>
      obtenerProductos() async {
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
        .eq(
          'activo',
          true,
        )
        .order('nombre');

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  // =====================================================
  // VENTAS
  // =====================================================

  Future<List<Map<String, dynamic>>>
      obtenerVentas() async {
    final response = await _supabase
        .from('ventas')
        .select('''
          id,
          folio,
          cliente_id,
          usuario_id,
          fecha,
          subtotal,
          impuestos,
          descuento,
          total,
          metodo_pago,
          estado,
          notas,
          clientes (
            id,
            nombre,
            apellido
          )
        ''')
        .order(
          'fecha',
          ascending: false,
        );

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  // =====================================================
  // DETALLE DE VENTA
  // =====================================================

  Future<List<Map<String, dynamic>>>
      obtenerDetalleVenta(
    int ventaId,
  ) async {
    final response = await _supabase
        .from('detalle_ventas')
        .select('''
          id,
          venta_id,
          producto_id,
          cantidad,
          precio_unitario,
          descuento,
          subtotal,
          productos (
            id,
            codigo,
            nombre,
            imagen_url
          )
        ''')
        .eq(
          'venta_id',
          ventaId,
        )
        .order('id');

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  // =====================================================
  // REGISTRAR VENTA
  // =====================================================

  Future<int> registrarVenta({
    int? clienteId,
    required List<ItemVenta> items,
    double descuento = 0,
    double impuestos = 0,
    required String metodoPago,
    String? notas,
  }) async {
    // ===================================================
    // VALIDACIONES GENERALES
    // ===================================================

    if (items.isEmpty) {
      throw Exception(
        'Agrega productos a la venta.',
      );
    }

    if (descuento < 0) {
      throw Exception(
        'El descuento general no puede ser negativo.',
      );
    }

    if (impuestos < 0) {
      throw Exception(
        'Los impuestos no pueden ser negativos.',
      );
    }

    // ===================================================
    // NORMALIZAR PRODUCTOS
    // ===================================================
    //
    // Aunque Flutter ya evita duplicados,
    // aquí volvemos a agrupar por producto.
    //
    // Esto evita mandar dos registros del
    // mismo producto por accidente.
    // ===================================================

    final Map<int, Map<String, dynamic>>
        productosNormalizados = {};

    for (final item in items) {
      final productoId =
          item.producto.id;

      final cantidad =
          item.cantidad;

      final precio =
          item.precioUnitario;

      final descuentoItem =
          item.descuento;

      // -----------------------------------------------
      // VALIDACIONES
      // -----------------------------------------------

      if (cantidad <= 0) {
        throw Exception(
          'La cantidad de ${item.producto.nombre} debe ser mayor a 0.',
        );
      }

      if (cantidad >
          item.producto.stock) {
        throw Exception(
          'No hay suficiente stock de ${item.producto.nombre}. '
          'Disponible: ${item.producto.stock}.',
        );
      }

      if (precio < 0) {
        throw Exception(
          'El precio de ${item.producto.nombre} no puede ser negativo.',
        );
      }

      if (descuentoItem < 0) {
        throw Exception(
          'El descuento de ${item.producto.nombre} no puede ser negativo.',
        );
      }

      // -----------------------------------------------
      // PRODUCTO YA EXISTENTE
      // -----------------------------------------------

      if (productosNormalizados
          .containsKey(productoId)) {
        final existente =
            productosNormalizados[
                productoId]!;

        final cantidadAnterior =
            existente['cantidad'] as int;

        final nuevaCantidad =
            cantidadAnterior +
                cantidad;

        if (nuevaCantidad >
            item.producto.stock) {
          throw Exception(
            'No hay suficiente stock de ${item.producto.nombre}. '
            'Disponible: ${item.producto.stock}.',
          );
        }

        existente['cantidad'] =
            nuevaCantidad;

        existente['precio_unitario'] =
            precio;

        existente['descuento'] =
            descuentoItem;
      } else {
        // ---------------------------------------------
        // PRODUCTO NUEVO
        // ---------------------------------------------

        productosNormalizados[
            productoId] = {
          'producto_id':
              productoId,

          'cantidad':
              cantidad,

          'precio_unitario':
              precio,

          'descuento':
              descuentoItem,
        };
      }
    }

    final itemsJson =
        productosNormalizados
            .values
            .toList();

    // ===================================================
    // DEBUG
    // ===================================================
    //
    // Esto te permitirá ver exactamente qué
    // está llegando a PostgreSQL.
    // ===================================================

    print(
      '================ VENTA ================',
    );

    print(
      'Cliente: $clienteId',
    );

    print(
      'Productos enviados:',
    );

    for (final item
        in itemsJson) {
      print(item);
    }

    print(
      'Descuento: $descuento',
    );

    print(
      'Impuestos: $impuestos',
    );

    print(
      'Método: $metodoPago',
    );

    print(
      '=======================================',
    );

    // ===================================================
    // RPC
    // ===================================================

    final response =
        await _supabase.rpc(
      'registrar_venta',
      params: {
        'p_cliente_id':
            clienteId,

        'p_items':
            itemsJson,

        'p_descuento':
            descuento,

        'p_impuestos':
            impuestos,

        'p_metodo_pago':
            metodoPago.trim(),

        'p_notas':
            notas?.trim(),
      },
    );

    // ===================================================
    // ID DE VENTA
    // ===================================================

    if (response == null) {
      throw Exception(
        'Supabase no devolvió el ID de la venta.',
      );
    }

    if (response is int) {
      return response;
    }

    if (response is num) {
      return response.toInt();
    }

    final ventaId =
        int.tryParse(
      response.toString(),
    );

    if (ventaId == null) {
      throw Exception(
        'Respuesta inválida al registrar la venta: $response',
      );
    }

    return ventaId;
  }
}