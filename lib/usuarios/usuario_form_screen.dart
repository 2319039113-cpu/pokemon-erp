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

  String _rol = 'ventas';

  bool _cargando = false;

  @override
  void dispose() {

    _nombreController.dispose();

    _apellidoController.dispose();

    _emailController.dispose();

    super.dispose();
  }

  Future<void> _enviarInvitacion() async {

    if (!_formKey.currentState!
        .validate()) {

      return;
    }

    setState(() {
      _cargando = true;
    });

    try {

      await _usuarioService
          .invitarEmpleado(
        email: _emailController.text,
        nombre: _nombreController.text,
        apellido: _apellidoController.text,
        rol: _rol,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Invitación enviada correctamente.',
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

  String _nombreRol(String rol) {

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

  @override
  Widget build(BuildContext context) {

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

            const SizedBox(height: 20),

            const Text(
              'Invitar empleado',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            TextFormField(

              controller:
                  _nombreController,

              decoration:
                  const InputDecoration(
                labelText: 'Nombre',
                prefixIcon:
                    Icon(Icons.person),
                border:
                    OutlineInputBorder(),
              ),

              validator: (value) {

                if (value == null ||
                    value.trim().isEmpty) {

                  return 'Ingresa el nombre';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(

              controller:
                  _apellidoController,

              decoration:
                  const InputDecoration(
                labelText: 'Apellido',
                prefixIcon:
                    Icon(Icons.person_outline),
                border:
                    OutlineInputBorder(),
              ),

              validator: (value) {

                if (value == null ||
                    value.trim().isEmpty) {

                  return 'Ingresa el apellido';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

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
                    Icon(Icons.email),
                border:
                    OutlineInputBorder(),
              ),

              validator: (value) {

                if (value == null ||
                    value.trim().isEmpty) {

                  return 'Ingresa el correo';
                }

                if (!value.contains('@')) {

                  return 'Correo inválido';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(

              initialValue: _rol,

              decoration:
                  const InputDecoration(
                labelText: 'Rol',
                prefixIcon:
                    Icon(Icons.badge),
                border:
                    OutlineInputBorder(),
              ),

              items: const [

                DropdownMenuItem(
                  value:
                      'inventario',
                  child:
                      Text('Inventario'),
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
                      Text('Ventas'),
                ),
              ],

              onChanged: (value) {

                if (value != null) {

                  setState(() {
                    _rol = value;
                  });
                }
              },
            ),

            const SizedBox(height: 30),

            SizedBox(

              height: 54,

              child: FilledButton.icon(

                onPressed:
                    _cargando
                        ? null
                        : _enviarInvitacion,

                icon: _cargando

                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )

                    : const Icon(
                        Icons.send,
                      ),

                label: Text(
                  _cargando
                      ? 'ENVIANDO...'
                      : 'ENVIAR INVITACIÓN',
                ),
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'El empleado recibirá un correo '
              'para activar su cuenta.',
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