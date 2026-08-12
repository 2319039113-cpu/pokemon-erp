import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class RecuperarPasswordScreen extends StatefulWidget {
  const RecuperarPasswordScreen({super.key});

  @override
  State<RecuperarPasswordScreen> createState() =>
      _RecuperarPasswordScreenState();
}

class _RecuperarPasswordScreenState
    extends State<RecuperarPasswordScreen> {

  final AuthService _authService = AuthService();

  final TextEditingController _emailController =
      TextEditingController();

  bool _cargando = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _recuperar() async {

    final email = _emailController.text.trim();

    if (email.isEmpty) {

      _mostrarMensaje(
        'Escribe tu correo electrónico',
      );

      return;
    }

    setState(() {
      _cargando = true;
    });

    try {

      await _authService.recuperarPassword(email);

      if (!mounted) return;

      _mostrarMensaje(
        'Revisa tu correo electrónico.',
      );

    } catch (e) {

      _mostrarMensaje(
        'No se pudo enviar el correo: ${e.toString()}',
      );

    } finally {

      if (mounted) {

        setState(() {
          _cargando = false;
        });

      }
    }
  }

  void _mostrarMensaje(String mensaje) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Recuperar contraseña',
        ),
      ),

      body: Padding(

        padding: const EdgeInsets.all(24),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.stretch,

          children: [

            const SizedBox(height: 30),

            const Icon(
              Icons.lock_reset,
              size: 80,
              color: Colors.red,
            ),

            const SizedBox(height: 25),

            const Text(
              'Recuperar contraseña',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Introduce tu correo y te enviaremos '
              'un enlace para restablecer tu contraseña.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 30),

            TextField(

              controller: _emailController,

              keyboardType:
                  TextInputType.emailAddress,

              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon:
                    Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(

              height: 52,

              child: FilledButton(

                onPressed:
                    _cargando
                        ? null
                        : _recuperar,

                child: _cargando
                    ? const CircularProgressIndicator()
                    : const Text(
                        'ENVIAR ENLACE',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}