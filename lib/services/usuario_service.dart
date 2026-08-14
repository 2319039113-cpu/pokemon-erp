import 'package:supabase_flutter/supabase_flutter.dart';

class UsuarioService {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  // =====================================================
  // OBTENER MI PERFIL
  // =====================================================

  Future<Map<String, dynamic>?>
      obtenerMiPerfil() async {
    final usuario =
        _supabase.auth.currentUser;

    if (usuario == null) {
      return null;
    }

    final response =
        await _supabase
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
            .eq(
              'id',
              usuario.id,
            )
            .maybeSingle();

    return response;
  }

  // =====================================================
  // OBTENER MI ROL
  // =====================================================

  Future<String?>
      obtenerMiRol() async {
    final perfil =
        await obtenerMiPerfil();

    if (perfil == null) {
      return null;
    }

    final rolData =
        perfil['roles'];

    if (rolData == null) {
      return null;
    }

    if (rolData
        is Map<String, dynamic>) {
      return rolData['nombre']
          ?.toString();
    }

    if (rolData is Map) {
      return rolData['nombre']
          ?.toString();
    }

    if (rolData is List &&
        rolData.isNotEmpty) {
      final primero =
          rolData.first;

      if (primero is Map) {
        return primero['nombre']
            ?.toString();
      }
    }

    return null;
  }

  // =====================================================
  // OBTENER USUARIOS
  // =====================================================

  Future<List<Map<String, dynamic>>>
      obtenerUsuarios() async {
    final response =
        await _supabase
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
  // CAMBIAR ESTADO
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
        .eq(
          'id',
          userId,
        );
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
        .eq(
          'id',
          userId,
        );
  }

  // =====================================================
  // CREAR EMPLEADO
  // =====================================================

  Future<void> invitarEmpleado({
    required String email,
    required String nombre,
    required String apellido,
    required String password,
    required String rol,
  }) async {
    final usuario =
        _supabase.auth.currentUser;

    if (usuario == null) {
      throw Exception(
        'No hay una sesión activa.',
      );
    }

    if (password.length < 8) {
      throw Exception(
        'La contraseña debe tener al menos 8 caracteres.',
      );
    }

    final response =
        await _supabase.functions.invoke(
      'invitar-empleado',
      body: {
        'email':
            email.trim().toLowerCase(),

        'nombre':
            nombre.trim(),

        'apellido':
            apellido.trim(),

        'password':
            password,

        'rol':
            rol.trim(),
      },
    );

    final data =
        response.data;

    if (response.status < 200 ||
        response.status >= 300) {
      String mensaje =
          'No se pudo crear el usuario.';

      if (data is Map &&
          data['error'] != null) {
        mensaje =
            data['error'].toString();
      }

      throw Exception(
        mensaje,
      );
    }

    if (data is Map &&
        data['success'] != true) {
      throw Exception(
        data['error']?.toString() ??
            'No se pudo crear el usuario.',
      );
    }
  }
}