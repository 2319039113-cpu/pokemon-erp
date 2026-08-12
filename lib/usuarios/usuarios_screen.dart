import 'package:flutter/material.dart';

import '../../models/usuario.dart';
import '../../services/usuario_service.dart';
import 'usuario_form_screen.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() =>
      _UsuariosScreenState();
}

class _UsuariosScreenState
    extends State<UsuariosScreen> {

  final UsuarioService _usuarioService =
      UsuarioService();

  List<Usuario> _usuarios = [];

  bool _cargando = true;

  @override
  void initState() {
    super.initState();

    _cargarUsuarios();
  }

  Future<void> _cargarUsuarios() async {

    setState(() {
      _cargando = true;
    });

    try {

      final data =
          await _usuarioService
              .obtenerUsuarios();

      setState(() {

        _usuarios = data
            .map(
              (item) =>
                  Usuario.fromMap(item),
            )
            .toList();

      });

    } catch (e) {

      _mostrarMensaje(
        'Error cargando usuarios: $e',
      );

    } finally {

      if (mounted) {

        setState(() {
          _cargando = false;
        });
      }
    }
  }

  Future<void> _nuevoEmpleado() async {

    final resultado =
        await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const UsuarioFormScreen(),
      ),
    );

    if (resultado == true) {
      _cargarUsuarios();
    }
  }

  Future<void> _cambiarEstado(
    Usuario usuario,
  ) async {

    try {

      await _usuarioService
          .cambiarEstadoUsuario(
        usuario.id,
        !usuario.activo,
      );

      _mostrarMensaje(
        usuario.activo
            ? 'Usuario desactivado.'
            : 'Usuario activado.',
      );

      _cargarUsuarios();

    } catch (e) {

      _mostrarMensaje(
        'No se pudo cambiar el estado: $e',
      );
    }
  }

  void _mostrarMensaje(String mensaje) {

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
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
          'Usuarios',
        ),
      ),

      floatingActionButton:
          FloatingActionButton.extended(

        onPressed:
            _nuevoEmpleado,

        icon: const Icon(
          Icons.person_add,
        ),

        label: const Text(
          'Nuevo empleado',
        ),
      ),

      body: _cargando

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : RefreshIndicator(

              onRefresh:
                  _cargarUsuarios,

              child: _usuarios.isEmpty

                  ? ListView(
                      children: const [

                        SizedBox(
                          height: 250,
                        ),

                        Center(
                          child: Text(
                            'No hay usuarios.',
                          ),
                        ),
                      ],
                    )

                  : ListView.builder(

                      padding:
                          const EdgeInsets.all(
                        16,
                      ),

                      itemCount:
                          _usuarios.length,

                      itemBuilder:
                          (context, index) {

                        final usuario =
                            _usuarios[index];

                        return Card(

                          margin:
                              const EdgeInsets.only(
                            bottom: 12,
                          ),

                          child: ListTile(

                            leading: CircleAvatar(

                              child: Text(
                                usuario.nombre
                                        ?.isNotEmpty ==
                                    true
                                    ? usuario
                                        .nombre![0]
                                        .toUpperCase()
                                    : '?',
                              ),
                            ),

                            title: Text(
                              usuario
                                      .nombreCompleto
                                      .isEmpty
                                  ? 'Sin nombre'
                                  : usuario
                                      .nombreCompleto,
                            ),

                            subtitle: Column(

                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                              children: [

                                const SizedBox(
                                  height: 4,
                                ),

                                Text(
                                  usuario
                                      .nombreRol,
                                ),

                                Text(
                                  usuario.activo
                                      ? 'Activo'
                                      : 'Inactivo',
                                  style: TextStyle(
                                    color:
                                        usuario.activo
                                            ? Colors.green
                                            : Colors.red,
                                  ),
                                ),
                              ],
                            ),

                            trailing:
                                PopupMenuButton<String>(

                              onSelected:
                                  (value) {

                                if (value ==
                                    'estado') {

                                  _cambiarEstado(
                                    usuario,
                                  );
                                }
                              },

                              itemBuilder:
                                  (context) => [

                                PopupMenuItem(
                                  value:
                                      'estado',

                                  child: Text(
                                    usuario.activo
                                        ? 'Desactivar'
                                        : 'Activar',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}