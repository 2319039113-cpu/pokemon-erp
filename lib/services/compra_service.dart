import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/item_compra.dart';

class CompraService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // =========================================================
  // PROVEEDORES
  // =========================================================

  Future<List<Map<String, dynamic>>> obtenerProveedores() async {
    final response = await _supabase
        .from('proveedores')
        .select()
        .order('nombre_empresa');

    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> obtenerProveedoresActivos() async {
    final response = await _supabase
        .from('proveedores')
        .select()
        .eq('activo', true)
        .order('nombre_empresa');

    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> crearProveedor({
    required String nombreEmpresa,
    String? contacto,
    String? telefono,
    String? email,
    String? direccion,
    String? rfc,
    String? notas,
  }) async {
    await _supabase.from('proveedores').insert({
      'nombre_empresa': nombreEmpresa.trim(),
      'contacto': contacto?.trim(),
      'telefono': telefono?.trim(),
      'email': email?.trim(),
      'direccion': direccion?.trim(),
      'rfc': rfc?.trim(),
      'notas': notas?.trim(),
      'activo': true,
    });
  }

  Future<void> editarProveedor({
    required int id,
    required String nombreEmpresa,
    String? contacto,
    String? telefono,
    String? email,
    String? direccion,
    String? rfc,
    String? notas,
  }) async {
    await _supabase
        .from('proveedores')
        .update({
          'nombre_empresa': nombreEmpresa.trim(),
          'contacto': contacto?.trim(),
          'telefono': telefono?.trim(),
          'email': email?.trim(),
          'direccion': direccion?.trim(),
          'rfc': rfc?.trim(),
          'notas': notas?.trim(),
          'actualizado_en': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> cambiarEstadoProveedor({
    required int id,
    required bool activo,
  }) async {
    await _supabase
        .from('proveedores')
        .update({
          'activo': activo,
        })
        .eq('id', id);
  }

  // =========================================================
  // PRODUCTOS
  // =========================================================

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
        .eq('activo', true)
        .order('nombre');

    return List<Map<String, dynamic>>.from(response);
  }

  // =========================================================
  // COMPRAS
  // =========================================================

  Future<List<Map<String, dynamic>>> obtenerCompras() async {
    final response = await _supabase
        .from('compras')
        .select('''
          id,
          folio,
          proveedor_id,
          usuario_id,
          fecha,
          fecha_recepcion,
          subtotal,
          impuestos,
          total,
          estado,
          notas,
          proveedores (
            id,
            nombre_empresa
          )
        ''')
        .order(
          'fecha',
          ascending: false,
        );

    return List<Map<String, dynamic>>.from(response);
  }

  // =========================================================
  // DETALLE DE COMPRA
  // =========================================================

  Future<List<Map<String, dynamic>>> obtenerDetalleCompra(
    int compraId,
  ) async {
    final response = await _supabase
        .from('detalle_compras')
        .select('''
          id,
          compra_id,
          producto_id,
          cantidad,
          precio_unitario,
          subtotal,
          productos (
            id,
            codigo,
            nombre,
            imagen_url
          )
        ''')
        .eq('compra_id', compraId)
        .order('id');

    return List<Map<String, dynamic>>.from(response);
  }

  // =========================================================
  // REGISTRAR COMPRA
  // =========================================================

  Future<int> registrarCompra({
    required int proveedorId,
    required List<ItemCompra> items,
    double impuestos = 0,
    String? notas,
    String estado = 'recibida',
  }) async {
    if (items.isEmpty) {
      throw Exception(
        'La compra debe contener al menos un producto.',
      );
    }

    if (impuestos < 0) {
      throw Exception(
        'Los impuestos no pueden ser negativos.',
      );
    }

    if (estado != 'recibida' && estado != 'pendiente') {
      throw Exception(
        'Estado de compra inválido.',
      );
    }

    final response = await _supabase.rpc(
      'registrar_compra',
      params: {
        'p_proveedor_id': proveedorId,
        'p_items': items.map((item) => item.toMap()).toList(),
        'p_impuestos': impuestos,
        'p_notas': notas?.trim(),
        'p_estado': estado,
      },
    );

    if (response is int) {
      return response;
    }

    return int.parse(response.toString());
  }

  // =========================================================
  // RECIBIR COMPRA PENDIENTE
  // =========================================================

  Future<void> recibirCompra(
    int compraId,
  ) async {
    await _supabase.rpc(
      'recibir_compra',
      params: {
        'p_compra_id': compraId,
      },
    );
  }
}