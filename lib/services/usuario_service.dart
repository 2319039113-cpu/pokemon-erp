import 'package:supabase_flutter/supabase_flutter.dart';

class UsuarioService {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  // =====================================================
  // OBTENER MI PERFIL
  // =====================================================

  Future<Map<String, dynamic>?> obtenerMiPerfil() async {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      return null;
    }

    final response = await _supabase
        .from('profiles')
        .select('''
          id,
          nombre,
          apellido,
          telefono,
          activo,
          rol_id,
          roles (
            id,
            nombre,
            descripcion
          )
        ''')
        .eq('id', usuario.id)
        .maybeSingle();

    return response;
  }

  // =====================================================
  // OBTENER MI ROL
  // =====================================================

  Future<String?> obtenerMiRol() async {
    final perfil = await obtenerMiPerfil();

    if (perfil == null) {
      return null;
    }

    final rolData = perfil['roles'];

    if (rolData == null) {
      return null;
    }

    if (rolData is Map<String, dynamic>) {
      return rolData['nombre']?.toString();
    }

    if (rolData is List && rolData.isNotEmpty) {
      final primerRol = rolData.first;

      if (primerRol is Map<String, dynamic>) {
        return primerRol['nombre']?.toString();
      }

      if (primerRol is Map) {
        return primerRol['nombre']?.toString();
      }
    }

    return null;
  }

  // =====================================================
  // OBTENER TODOS LOS USUARIOS
  // =====================================================

  Future<List<Map<String, dynamic>>>
      obtenerUsuarios() async {
    final response = await _supabase
        .from('profiles')
        .select('''
          id,
          nombre,
          apellido,
          telefono,
          activo,
          rol_id,
          roles (
            id,
            nombre,
            descripcion
          )
        ''')
        .order('nombre');

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  // =====================================================
  // CAMBIAR ESTADO DE USUARIO
  // =====================================================

  Future<void> cambiarEstadoUsuario(
    String userId,
    bool activo,
  ) async {
    await _supabase
        .from('profiles')
        .update({
          'activo': activo,
        })
        .eq('id', userId);
  }

  // =====================================================
  // CAMBIAR ROL
  // =====================================================

  Future<void> cambiarRolUsuario(
    String userId,
    int rolId,
  ) async {
    await _supabase
        .from('profiles')
        .update({
          'rol_id': rolId,
        })
        .eq('id', userId);
  }

  // =====================================================
  // INVITAR EMPLEADO
  // =====================================================

  Future<void> invitarEmpleado({
    required String email,
    required String nombre,
    required String apellido,
    required String rol,
  }) async {
    final usuario = _supabase.auth.currentUser;

    if (usuario == null) {
      throw Exception(
        'No hay una sesión activa.',
      );
    }

    final session = _supabase.auth.currentSession;

    if (session == null) {
      throw Exception(
        'La sesión actual no es válida.',
      );
    }

    final response =
        await _supabase.functions.invoke(
      'invitar-empleado',
      body: {
        'email': email.trim().toLowerCase(),
        'nombre': nombre.trim(),
        'apellido': apellido.trim(),
        'rol': rol.trim(),
      },
    );

    final data = response.data;

    if (response.status < 200 ||
        response.status >= 300) {
      String mensaje =
          'No se pudo enviar la invitación.';

      if (data is Map &&
          data['error'] != null) {
        mensaje = data['error'].toString();
      }

      throw Exception(mensaje);
    }

    if (data is Map) {
      if (data['success'] == false) {
        throw Exception(
          data['error']?.toString() ??
              'No se pudo enviar la invitación.',
        );
      }

      if (data['error'] != null) {
        throw Exception(
          data['error'].toString(),
        );
      }
    }
  }
}