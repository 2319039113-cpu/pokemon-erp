import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  User? get usuarioActual =>
      _supabase.auth.currentUser;

  Session? get sesionActual =>
      _supabase.auth.currentSession;

  Future<AuthResponse> iniciarSesion({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth
        .signInWithPassword(
      email:
          email.trim().toLowerCase(),

      password:
          password,
    );
  }

  Future<bool>
      iniciarSesionConGoogle() async {
    return await _supabase.auth
        .signInWithOAuth(
      OAuthProvider.google,

      redirectTo:
          kIsWeb
              ? null
              : 'pokemonerp://login-callback/',
    );
  }

  Future<void> cerrarSesion() async {
    await _supabase.auth.signOut();
  }

  Future<void> recuperarPassword(
    String email,
  ) async {
    await _supabase.auth
        .resetPasswordForEmail(
      email.trim().toLowerCase(),

      redirectTo:
          'pokemonerp://reset-password/',
    );
  }
}