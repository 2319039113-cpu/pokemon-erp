import 'package:flutter/material.dart';

import '../../services/usuario_service.dart';

class UsuarioFormScreen extends StatefulWidget {
  const UsuarioFormScreen({super.key});

  @override
  State<UsuarioFormScreen> createState() =>
      _UsuarioFormScreenState();
}

class _UsuarioFormScreenState
    extends State<UsuarioFormScreen> {
  final UsuarioService _usuarioService =
      UsuarioService();

  final _formKey =
      GlobalKey<FormState>();

  final _nombreController =
      TextEditingController();

  final _apellidoController =
      TextEditingController();

  final _emailController =
      TextEditingController();

  final _passwordController =
      TextEditingController();

  final _confirmarPasswordController =
      TextEditingController();

  String _rol = 'ventas';

  bool _cargando = false;

  bool _ocultarPassword = true;
  bool _ocultarConfirmacion = true;

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmarPasswordController.dispose();

    super.dispose();
  }

  // =====================================================
  // CREAR USUARIO
  // =====================================================

  Future<void> _crearUsuario() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _cargando = true;
    });

    try {
      await _usuarioService.invitarEmpleado(
        email: _emailController.text,
        nombre: _nombreController.text,
        apellido: _apellidoController.text,
        password: _passwordController.text,
        rol: _rol,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Usuario creado correctamente.',
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Error: $e',
          ),
        ),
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
  // NOMBRE DEL ROL
  // =====================================================

  String _nombreRol(
    String rol,
  ) {
    switch (rol) {
      case 'inventario':
        return 'Inventario';

      case 'compras_finanzas':
        return 'Compras y Finanzas';

      case 'ventas':
        return 'Ventas';

      default:
        return rol;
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
        title: const Text(
          'Nuevo empleado',
        ),
      ),

      body: Form(
        key: _formKey,

        child: ListView(
          padding:
              const EdgeInsets.all(24),

          children: [
            const Icon(
              Icons.person_add,
              size: 80,
              color: Colors.red,
            ),

            const SizedBox(
              height: 20,
            ),

            const Text(
              'Crear empleado',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            const Text(
              'El administrador asignará una contraseña inicial al empleado.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(
              height: 30,
            ),

            // =================================================
            // NOMBRE
            // =================================================

            TextFormField(
              controller:
                  _nombreController,

              decoration:
                  const InputDecoration(
                labelText: 'Nombre',

                prefixIcon:
                    Icon(
                  Icons.person,
                ),

                border:
                    OutlineInputBorder(),
              ),

              validator:
                  (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Ingresa el nombre';
                }

                return null;
              },
            ),

            const SizedBox(
              height: 16,
            ),

            // =================================================
            // APELLIDO
            // =================================================

            TextFormField(
              controller:
                  _apellidoController,

              decoration:
                  const InputDecoration(
                labelText: 'Apellido',

                prefixIcon:
                    Icon(
                  Icons.person_outline,
                ),

                border:
                    OutlineInputBorder(),
              ),

              validator:
                  (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Ingresa el apellido';
                }

                return null;
              },
            ),

            const SizedBox(
              height: 16,
            ),

            // =================================================
            // CORREO
            // =================================================

            TextFormField(
              controller:
                  _emailController,

              keyboardType:
                  TextInputType.emailAddress,

              decoration:
                  const InputDecoration(
                labelText:
                    'Correo electrónico',

                prefixIcon:
                    Icon(
                  Icons.email,
                ),

                border:
                    OutlineInputBorder(),
              ),

              validator:
                  (value) {
                final correo =
                    value?.trim() ?? '';

                if (correo.isEmpty) {
                  return 'Ingresa el correo';
                }

                final regex =
                    RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                );

                if (!regex.hasMatch(
                  correo,
                )) {
                  return 'Correo inválido';
                }

                return null;
              },
            ),

            const SizedBox(
              height: 16,
            ),

            // =================================================
            // CONTRASEÑA
            // =================================================

            TextFormField(
              controller:
                  _passwordController,

              obscureText:
                  _ocultarPassword,

              decoration:
                  InputDecoration(
                labelText:
                    'Contraseña inicial',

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

                if (value.length < 8) {
                  return 'Debe tener al menos 8 caracteres';
                }

                return null;
              },
            ),

            const SizedBox(
              height: 16,
            ),

            // =================================================
            // CONFIRMAR CONTRASEÑA
            // =================================================

            TextFormField(
              controller:
                  _confirmarPasswordController,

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
                    _passwordController.text) {
                  return 'Las contraseñas no coinciden';
                }

                return null;
              },
            ),

            const SizedBox(
              height: 16,
            ),

            // =================================================
            // ROL
            // =================================================

            DropdownButtonFormField<String>(
              initialValue:
                  _rol,

              decoration:
                  const InputDecoration(
                labelText: 'Rol',

                prefixIcon:
                    Icon(
                  Icons.badge,
                ),

                border:
                    OutlineInputBorder(),
              ),

              items:
                  const [
                DropdownMenuItem(
                  value:
                      'inventario',

                  child:
                      Text(
                    'Inventario',
                  ),
                ),

                DropdownMenuItem(
                  value:
                      'compras_finanzas',

                  child:
                      Text(
                    'Compras y Finanzas',
                  ),
                ),

                DropdownMenuItem(
                  value:
                      'ventas',

                  child:
                      Text(
                    'Ventas',
                  ),
                ),
              ],

              onChanged:
                  (value) {
                if (value != null) {
                  setState(() {
                    _rol =
                        value;
                  });
                }
              },
            ),

            const SizedBox(
              height: 12,
            ),

            Text(
              'Rol seleccionado: ${_nombreRol(_rol)}',
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(
              height: 30,
            ),

            // =================================================
            // CREAR
            // =================================================

            SizedBox(
              height: 54,

              child:
                  FilledButton.icon(
                onPressed:
                    _cargando
                        ? null
                        : _crearUsuario,

                icon:
                    _cargando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.person_add,
                          ),

                label:
                    Text(
                  _cargando
                      ? 'CREANDO...'
                      : 'CREAR USUARIO',
                ),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            const Text(
              'El empleado podrá iniciar sesión inmediatamente con su correo y la contraseña inicial asignada.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}