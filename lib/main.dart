import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/auth/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url:
        'https://ceecgrmjxnbdegjccgtb.supabase.co',

    anonKey:
        'sb_publishable_d_QDpDV-XSmMIjW9gfNCIA_NkSs9GzR',
  );

  runApp(
    const MyApp(),
  );
}

class MyApp
    extends StatelessWidget {
  const MyApp({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return MaterialApp(
      debugShowCheckedModeBanner:
          false,

      title:
          'Pokémon ERP',

      theme:
          ThemeData(
        colorScheme:
            ColorScheme.fromSeed(
          seedColor:
              Colors.red,
        ),

        useMaterial3:
            true,
      ),

      home:
          const AuthGate(),
    );
  }
}

class AuthGate
    extends StatefulWidget {
  const AuthGate({
    super.key,
  });

  @override
  State<AuthGate> createState() =>
      _AuthGateState();
}

class _AuthGateState
    extends State<AuthGate> {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  StreamSubscription<AuthState>?
      _subscription;

  Session? _session;

  bool _cargando =
      true;

  @override
  void initState() {
    super.initState();

    _session =
        _supabase.auth.currentSession;

    _escucharAuth();

    Future.microtask(
      _resolverInicial,
    );
  }

  Future<void> _resolverInicial() async {
    await Future<void>.delayed(
      const Duration(
        milliseconds: 300,
      ),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _session =
          _supabase.auth.currentSession;

      _cargando =
          false;
    });
  }

  void _escucharAuth() {
    _subscription =
        _supabase.auth.onAuthStateChange.listen(
      (authState) {
        if (!mounted) {
          return;
        }

        setState(() {
          _session =
              authState.session;

          _cargando =
              false;
        });
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();

    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (_cargando) {
      return const Scaffold(
        body:
            Center(
          child:
              CircularProgressIndicator(),
        ),
      );
    }

    if (_session == null) {
      return const LoginScreen();
    }

    return const DashboardScreen();
  }
}