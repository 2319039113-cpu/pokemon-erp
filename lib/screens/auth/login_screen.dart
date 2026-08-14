import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import 'recuperar_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {
  final AuthService _authService =
      AuthService();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  bool _cargando = false;
  bool _ocultarPassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // =====================================================
  // LOGIN CORREO + CONTRASEÑA
  // =====================================================

  Future<void> _iniciarSesion() async {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      _mostrarMensaje(
        'Ingresa tu correo y contraseña',
      );

      return;
    }

    setState(() {
      _cargando = true;
    });

    try {
      await _authService.iniciarSesion(
        email:
            _emailController.text,
        password:
            _passwordController.text,
      );
    } catch (e) {
      _mostrarMensaje(
        'No se pudo iniciar sesión: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  // =====================================================
  // LOGIN GOOGLE
  // =====================================================

  Future<void> _loginGoogle() async {
    setState(() {
      _cargando = true;
    });

    try {
      await _authService
          .iniciarSesionConGoogle();
    } catch (e) {
      _mostrarMensaje(
        'Error con Google: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  // =====================================================
  // MENSAJE
  // =====================================================

  void _mostrarMensaje(
    String mensaje,
  ) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
        ),
      ),
    );
  }

  // =====================================================
  // UI
  // =====================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.all(
              28,
            ),

            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(
                maxWidth: 450,
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .stretch,

                children: [
                  const Icon(
                    Icons.catching_pokemon,
                    size: 90,
                    color: Colors.red,
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  const Text(
                    'Pokémon ERP',
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  const Text(
                    'Sistema de gestión empresarial',
                    textAlign:
                        TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(
                    height: 40,
                  ),

                  // =================================================
                  // CORREO
                  // =================================================

                  TextField(
                    controller:
                        _emailController,

                    keyboardType:
                        TextInputType
                            .emailAddress,

                    decoration:
                        const InputDecoration(
                      labelText:
                          'Correo electrónico',

                      prefixIcon:
                          Icon(
                        Icons.email_outlined,
                      ),

                      border:
                          OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  // =================================================
                  // PASSWORD
                  // =================================================

                  TextField(
                    controller:
                        _passwordController,

                    obscureText:
                        _ocultarPassword,

                    decoration:
                        InputDecoration(
                      labelText:
                          'Contraseña',

                      prefixIcon:
                          const Icon(
                        Icons.lock_outline,
                      ),

                      suffixIcon:
                          IconButton(
                        icon: Icon(
                          _ocultarPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),

                        onPressed: () {
                          setState(() {
                            _ocultarPassword =
                                !_ocultarPassword;
                          });
                        },
                      ),

                      border:
                          const OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  // =================================================
                  // RECUPERAR PASSWORD
                  // =================================================

                  Align(
                    alignment:
                        Alignment.centerRight,

                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const RecuperarPasswordScreen(),
                          ),
                        );
                      },

                      child: const Text(
                        '¿Olvidaste tu contraseña?',
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  // =================================================
                  // LOGIN NORMAL
                  // =================================================

                  SizedBox(
                    height: 52,

                    child: FilledButton(
                      onPressed:
                          _cargando
                              ? null
                              : _iniciarSesion,

                      child: _cargando
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'INICIAR SESIÓN',
                            ),
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  // =================================================
                  // DIVISOR
                  // =================================================

                  const Row(
                    children: [
                      Expanded(
                        child:
                            Divider(),
                      ),

                      Padding(
                        padding:
                            EdgeInsets.symmetric(
                          horizontal: 12,
                        ),

                        child:
                            Text('O'),
                      ),

                      Expanded(
                        child:
                            Divider(),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  // =================================================
                  // GOOGLE
                  // =================================================

                  SizedBox(
                    height: 52,

                    child:
                        OutlinedButton.icon(
                      onPressed:
                          _cargando
                              ? null
                              : _loginGoogle,

                      icon:
                          const Icon(
                        Icons.account_circle,
                      ),

                      label:
                          const Text(
                        'CONTINUAR CON GOOGLE',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}