import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<AuthResponse> iniciarSesion({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<bool> iniciarSesionGoogle() async {
    return await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'pokemonerp://login-callback/',
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  Future<void> cerrarSesion() async {
    await _supabase.auth.signOut();
  }

  Future<void> recuperarPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: 'pokemonerp://reset-password/',
    );
  }

  User? get usuarioActual {
    return _supabase.auth.currentUser;
  }

  Session? get sesionActual {
    return _supabase.auth.currentSession;
  }
}