import 'package:supabase_flutter/supabase_flutter.dart';

class FinanzasService {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  // =====================================================
  // RESUMEN
  // =====================================================

  Future<Map<String, dynamic>>
      obtenerResumen({
    required DateTime fechaInicio,
    required DateTime fechaFin,
  }) async {
    final response =
        await _supabase.rpc(
      'resumen_financiero',
      params: {
        'p_fecha_inicio':
            fechaInicio
                .toUtc()
                .toIso8601String(),

        'p_fecha_fin':
            fechaFin
                .toUtc()
                .toIso8601String(),
      },
    );

    if (response is List &&
        response.isNotEmpty) {
      return Map<String, dynamic>.from(
        response.first,
      );
    }

    if (response is Map) {
      return Map<String, dynamic>.from(
        response,
      );
    }

    throw Exception(
      'No se pudo obtener el resumen financiero.',
    );
  }

  // =====================================================
  // GASTOS
  // =====================================================

  Future<List<Map<String, dynamic>>>
      obtenerGastos() async {
    final response = await _supabase
        .from('gastos')
        .select('''
          id,
          usuario_id,
          concepto,
          descripcion,
          monto,
          fecha,
          categoria,
          metodo_pago,
          referencia,
          activo,
          creado_en
        ''')
        .order(
          'fecha',
          ascending: false,
        );

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  Future<void> crearGasto({
    required String concepto,
    String? descripcion,
    required double monto,
    required DateTime fecha,
    String? categoria,
    required String metodoPago,
    String? referencia,
  }) async {
    final usuario =
        _supabase.auth.currentUser;

    if (usuario == null) {
      throw Exception(
        'Usuario no autenticado.',
      );
    }

    await _supabase
        .from('gastos')
        .insert({
          'usuario_id':
              usuario.id,

          'concepto':
              concepto.trim(),

          'descripcion':
              descripcion?.trim(),

          'monto':
              monto,

          'fecha':
              fecha
                  .toUtc()
                  .toIso8601String(),

          'categoria':
              categoria?.trim(),

          'metodo_pago':
              metodoPago,

          'referencia':
              referencia?.trim(),

          'activo':
              true,
        });
  }

  Future<void> editarGasto({
    required int id,
    required String concepto,
    String? descripcion,
    required double monto,
    required DateTime fecha,
    String? categoria,
    required String metodoPago,
    String? referencia,
  }) async {
    await _supabase
        .from('gastos')
        .update({
          'concepto':
              concepto.trim(),

          'descripcion':
              descripcion?.trim(),

          'monto':
              monto,

          'fecha':
              fecha
                  .toUtc()
                  .toIso8601String(),

          'categoria':
              categoria?.trim(),

          'metodo_pago':
              metodoPago,

          'referencia':
              referencia?.trim(),
        })
        .eq('id', id);
  }

  Future<void> cambiarEstadoGasto({
    required int id,
    required bool activo,
  }) async {
    await _supabase
        .from('gastos')
        .update({
          'activo': activo,
        })
        .eq('id', id);
  }
}