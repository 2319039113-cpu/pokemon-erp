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
          'nombre':
              nombre.trim(),

          'apellido':
              apellido?.trim(),

          'telefono':
              telefono?.trim(),

          'email':
              email?.trim(),

          'direccion':
              direccion?.trim(),

          'activo':
              true,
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
          'nombre':
              nombre.trim(),

          'apellido':
              apellido?.trim(),

          'telefono':
              telefono?.trim(),

          'email':
              email?.trim(),

          'direccion':
              direccion?.trim(),

          'actualizado_en':
              DateTime.now()
                  .toIso8601String(),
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
  // DETALLE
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
  // REGISTRAR
  // =====================================================

  Future<int> registrarVenta({
    int? clienteId,
    required List<ItemVenta> items,
    double descuento = 0,
    double impuestos = 0,
    required String metodoPago,
    String? notas,
  }) async {
    if (items.isEmpty) {
      throw Exception(
        'Agrega productos a la venta.',
      );
    }

    final response =
        await _supabase.rpc(
      'registrar_venta',
      params: {
        'p_cliente_id':
            clienteId,
        'p_items':
            items
                .map(
                  (item) =>
                      item.toMap(),
                )
                .toList(),
        'p_descuento':
            descuento,
        'p_impuestos':
            impuestos,
        'p_metodo_pago':
            metodoPago,
        'p_notas':
            notas?.trim(),
      },
    );

    if (response is int) {
      return response;
    }

    return int.parse(
      response.toString(),
    );
  }
}