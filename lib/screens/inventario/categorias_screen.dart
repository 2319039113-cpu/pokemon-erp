import 'package:flutter/material.dart';

import '../../services/inventario_service.dart';

class CategoriasScreen extends StatefulWidget {
  const CategoriasScreen({super.key});

  @override
  State<CategoriasScreen> createState() =>
      _CategoriasScreenState();
}

class _CategoriasScreenState extends State<CategoriasScreen> {
  final InventarioService _service = InventarioService();

  List<Map<String, dynamic>> _categorias = [];

  bool _cargando = true;

  @override
  void initState() {
    super.initState();

    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data = await _service.obtenerCategorias();

      if (!mounted) return;

      setState(() {
        _categorias = data;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargando = false;
      });

      _mensaje('Error cargando categorías: $e');
    }
  }

  Future<void> _nuevaCategoria() async {
    final nombreController = TextEditingController();
    final descripcionController = TextEditingController();

    final guardar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Nueva categoría'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: descripcionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (nombreController.text.trim().isEmpty) {
                  return;
                }

                Navigator.pop(context, true);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (guardar != true) {
      return;
    }

    try {
      await _service.crearCategoria(
        nombre: nombreController.text,
        descripcion: descripcionController.text,
      );

      _mensaje('Categoría creada');

      await _cargar();
    } catch (e) {
      _mensaje('Error: $e');
    }
  }

  void _mensaje(String mensaje) {
    if (!mounted) return;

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
        title: const Text('Categorías'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nuevaCategoria,
        icon: const Icon(Icons.add),
        label: const Text('Categoría'),
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _categorias.isEmpty
              ? const Center(
                  child: Text(
                    'No hay categorías',
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _categorias.length,
                  itemBuilder: (context, index) {
                    final categoria = _categorias[index];

                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.category),
                        ),
                        title: Text(
                          categoria['nombre'] ?? '',
                        ),
                        subtitle: Text(
                          categoria['descripcion'] ??
                              'Sin descripción',
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}