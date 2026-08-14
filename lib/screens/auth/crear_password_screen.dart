import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../dashboard/dashboard_screen.dart';

class CrearPasswordScreen
    extends StatefulWidget {
  const CrearPasswordScreen({
    super.key,
  });

  @override
  State<CrearPasswordScreen> createState() =>
      _CrearPasswordScreenState();
}

class _CrearPasswordScreenState
    extends State<CrearPasswordScreen> {
  final _formKey =
      GlobalKey<FormState>();

  final TextEditingController _password =
      TextEditingController();

  final TextEditingController
      _confirmarPassword =
      TextEditingController();

  bool _guardando =
      false;

  bool _ocultarPassword =
      true;

  bool _ocultarConfirmacion =
      true;

  @override
  void dispose() {
    _password.dispose();

    _confirmarPassword.dispose();

    super.dispose();
  }

  // =====================================================
  // GUARDAR CONTRASEÑA
  // =====================================================

  Future<void> _guardarPassword() async {
    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    setState(() {
      _guardando =
          true;
    });

    try {
      final supabase =
          Supabase.instance.client;

      final usuario =
          supabase.auth.currentUser;

      if (usuario == null) {
        throw Exception(
          'No existe una sesión activa.',
        );
      }

      // ===================================================
      // CONSERVAR METADATA
      // ===================================================

      final metadata =
          Map<String, dynamic>.from(
        usuario.userMetadata ??
            <String, dynamic>{},
      );

      // Marcamos que ya terminó
      // el proceso de invitación.

      metadata[
              'password_configurada'] =
          true;

      // ===================================================
      // ACTUALIZAR USUARIO
      // ===================================================

      await supabase.auth.updateUser(
        UserAttributes(
          password:
              _password.text,

          data:
              metadata,
        ),
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Contraseña creada correctamente.',
          ),
        ),
      );

      // ===================================================
      // IR AL DASHBOARD
      // ===================================================

      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(
          builder: (_) =>
              const DashboardScreen(),
        ),

        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.message,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Error creando contraseña: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando =
              false;
        });
      }
    }
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading:
            false,

        title:
            const Text(
          'Configurar contraseña',
        ),
      ),

      body: Center(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(
            24,
          ),

          child: ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth:
                  450,
            ),

            child: Form(
              key:
                  _formKey,

              child: Column(
                children: [
                  const Icon(
                    Icons.lock_reset,
                    size:
                        85,
                  ),

                  const SizedBox(
                    height:
                        20,
                  ),

                  const Text(
                    'Crea tu contraseña',
                    textAlign:
                        TextAlign.center,
                    style:
                        TextStyle(
                      fontSize:
                          25,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height:
                        10,
                  ),

                  const Text(
                    'Esta será la contraseña que utilizarás para iniciar sesión en Pokémon ERP.',
                    textAlign:
                        TextAlign.center,
                  ),

                  const SizedBox(
                    height:
                        30,
                  ),

                  // =================================================
                  // PASSWORD
                  // =================================================

                  TextFormField(
                    controller:
                        _password,

                    obscureText:
                        _ocultarPassword,

                    decoration:
                        InputDecoration(
                      labelText:
                          'Contraseña',

                      prefixIcon:
                          const Icon(
                        Icons.lock,
                      ),

                      suffixIcon:
                          IconButton(
                        onPressed: () {
                          setState(() {
                            _ocultarPassword =
                                !_ocultarPassword;
                          });
                        },

                        icon: Icon(
                          _ocultarPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),

                      border:
                          const OutlineInputBorder(),
                    ),

                    validator:
                        (value) {
                      if (value == null ||
                          value.isEmpty) {
                        return 'Ingresa una contraseña';
                      }

                      if (value.length <
                          8) {
                        return 'Debe tener al menos 8 caracteres';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(
                    height:
                        15,
                  ),

                  // =================================================
                  // CONFIRMAR
                  // =================================================

                  TextFormField(
                    controller:
                        _confirmarPassword,

                    obscureText:
                        _ocultarConfirmacion,

                    decoration:
                        InputDecoration(
                      labelText:
                          'Confirmar contraseña',

                      prefixIcon:
                          const Icon(
                        Icons.lock_outline,
                      ),

                      suffixIcon:
                          IconButton(
                        onPressed: () {
                          setState(() {
                            _ocultarConfirmacion =
                                !_ocultarConfirmacion;
                          });
                        },

                        icon: Icon(
                          _ocultarConfirmacion
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),

                      border:
                          const OutlineInputBorder(),
                    ),

                    validator:
                        (value) {
                      if (value == null ||
                          value.isEmpty) {
                        return 'Confirma la contraseña';
                      }

                      if (value !=
                          _password.text) {
                        return 'Las contraseñas no coinciden';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(
                    height:
                        25,
                  ),

                  SizedBox(
                    width:
                        double.infinity,

                    height:
                        52,

                    child:
                        FilledButton.icon(
                      onPressed:
                          _guardando
                              ? null
                              : _guardarPassword,

                      icon:
                          const Icon(
                        Icons.check_circle,
                      ),

                      label: Text(
                        _guardando
                            ? 'GUARDANDO...'
                            : 'CREAR CONTRASEÑA',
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