import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardService {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  // =====================================================
  // RESUMEN GENERAL
  // =====================================================

  Future<Map<String, dynamic>>
      obtenerResumen() async {
    final response =
        await _supabase.rpc(
      'dashboard_resumen',
    );

    if (response is Map) {
      return Map<String, dynamic>.from(
        response,
      );
    }

    throw Exception(
      'No se pudo obtener el resumen del dashboard.',
    );
  }

  // =====================================================
  // VENTAS 7 DÍAS
  // =====================================================

  Future<List<Map<String, dynamic>>>
      obtenerVentasUltimos7Dias() async {
    final response =
        await _supabase.rpc(
      'dashboard_ventas_7_dias',
    );

    if (response is List) {
      return response
          .map(
            (item) =>
                Map<String, dynamic>.from(
              item,
            ),
          )
          .toList();
    }

    return [];
  }
}