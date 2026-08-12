import 'package:flutter/material.dart';

import '../../models/producto.dart';
import '../../services/inventario_service.dart';

class ProductoFormScreen
    extends StatefulWidget {
  final Producto? producto;

  const ProductoFormScreen({
    super.key,
    this.producto,
  });

  @override
  State<ProductoFormScreen>
      createState() =>
          _ProductoFormScreenState();
}

class _ProductoFormScreenState
    extends State<ProductoFormScreen> {
  final InventarioService _service =
      InventarioService();

  final _formKey =
      GlobalKey<FormState>();

  final _codigo =
      TextEditingController();

  final _nombre =
      TextEditingController();

  final _descripcion =
      TextEditingController();

  final _precioCompra =
      TextEditingController();

  final _precioVenta =
      TextEditingController();

  final _stockMinimo =
      TextEditingController();

  final _imagen =
      TextEditingController();

  List<Map<String, dynamic>>
      _categorias = [];

  int? _categoriaId;

  bool _cargando = false;
  bool _cargandoCategorias = true;

  bool get _editando =>
      widget.producto != null;

  @override
  void initState() {
    super.initState();

    final producto =
        widget.producto;

    if (producto != null) {
      _codigo.text =
          producto.codigo;

      _nombre.text =
          producto.nombre;

      _descripcion.text =
          producto.descripcion ?? '';

      _precioCompra.text =
          producto.precioCompra
              .toString();

      _precioVenta.text =
          producto.precioVenta
              .toString();

      _stockMinimo.text =
          producto.stockMinimo
              .toString();

      _imagen.text =
          producto.imagenUrl ?? '';

      _categoriaId =
          producto.categoriaId;
    }

    _cargarCategorias();
  }

  @override
  void dispose() {
    _codigo.dispose();
    _nombre.dispose();
    _descripcion.dispose();
    _precioCompra.dispose();
    _precioVenta.dispose();
    _stockMinimo.dispose();
    _imagen.dispose();

    super.dispose();
  }

  Future<void>
      _cargarCategorias() async {
    try {
      final data =
          await _service
              .obtenerCategorias();

      if (!mounted) return;

      setState(() {
        _categorias = data;
        _cargandoCategorias =
            false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _cargandoCategorias =
            false;
      });
    }
  }

  Future<void>
      _guardar() async {
    if (!_formKey.currentState!
        .validate()) {
      return;
    }

    setState(() {
      _cargando = true;
    });

    try {
      final precioCompra =
          double.parse(
        _precioCompra.text,
      );

      final precioVenta =
          double.parse(
        _precioVenta.text,
      );

      final stockMinimo =
          int.parse(
        _stockMinimo.text,
      );

      if (_editando) {
        await _service
            .editarProducto(
          id: widget.producto!.id,
          codigo: _codigo.text,
          nombre: _nombre.text,
          descripcion:
              _descripcion.text,
          categoriaId:
              _categoriaId,
          precioCompra:
              precioCompra,
          precioVenta:
              precioVenta,
          stockMinimo:
              stockMinimo,
          imagenUrl:
              _imagen.text,
        );
      } else {
        await _service
            .crearProducto(
          codigo: _codigo.text,
          nombre: _nombre.text,
          descripcion:
              _descripcion.text,
          categoriaId:
              _categoriaId,
          precioCompra:
              precioCompra,
          precioVenta:
              precioVenta,
          stockMinimo:
              stockMinimo,
          imagenUrl:
              _imagen.text,
        );
      }

      if (!mounted) return;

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

  String? _obligatorio(
    String? value,
  ) {
    if (value == null ||
        value.trim().isEmpty) {
      return 'Campo obligatorio';
    }

    return null;
  }

  String? _numero(
    String? value,
  ) {
    if (value == null ||
        value.trim().isEmpty) {
      return 'Campo obligatorio';
    }

    if (double.tryParse(value) ==
        null) {
      return 'Número inválido';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editando
              ? 'Editar producto'
              : 'Nuevo producto',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding:
              const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _codigo,
              decoration:
                  const InputDecoration(
                labelText: 'Código',
                border:
                    OutlineInputBorder(),
              ),
              validator:
                  _obligatorio,
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller: _nombre,
              decoration:
                  const InputDecoration(
                labelText:
                    'Nombre del producto',
                border:
                    OutlineInputBorder(),
              ),
              validator:
                  _obligatorio,
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _descripcion,
              maxLines: 3,
              decoration:
                  const InputDecoration(
                labelText:
                    'Descripción',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            if (_cargandoCategorias)
              const Center(
                child:
                    CircularProgressIndicator(),
              )
            else
              DropdownButtonFormField<
                  int>(
                value:
                    _categoriaId,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Categoría',
                  border:
                      OutlineInputBorder(),
                ),
                items:
                    _categorias.map(
                  (categoria) {
                    return DropdownMenuItem<
                        int>(
                      value:
                          categoria['id'],
                      child: Text(
                        categoria[
                                'nombre'] ??
                            '',
                      ),
                    );
                  },
                ).toList(),
                onChanged:
                    (value) {
                  setState(() {
                    _categoriaId =
                        value;
                  });
                },
              ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _precioCompra,
              keyboardType:
                  const TextInputType
                      .numberWithOptions(
                decimal: true,
              ),
              decoration:
                  const InputDecoration(
                labelText:
                    'Precio de compra',
                prefixText: '\$ ',
                border:
                    OutlineInputBorder(),
              ),
              validator: _numero,
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _precioVenta,
              keyboardType:
                  const TextInputType
                      .numberWithOptions(
                decimal: true,
              ),
              decoration:
                  const InputDecoration(
                labelText:
                    'Precio de venta',
                prefixText: '\$ ',
                border:
                    OutlineInputBorder(),
              ),
              validator: _numero,
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller:
                  _stockMinimo,
              keyboardType:
                  TextInputType.number,
              decoration:
                  const InputDecoration(
                labelText:
                    'Stock mínimo',
                border:
                    OutlineInputBorder(),
              ),
              validator:
                  (value) {
                if (value == null ||
                    int.tryParse(
                            value) ==
                        null) {
                  return 'Ingresa un número válido';
                }

                return null;
              },
            ),

            const SizedBox(
              height: 15,
            ),

            TextFormField(
              controller: _imagen,
              decoration:
                  const InputDecoration(
                labelText:
                    'URL de imagen',
                hintText:
                    'Opcional',
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 30,
            ),

            SizedBox(
              height: 52,
              child:
                  FilledButton(
                onPressed:
                    _cargando
                        ? null
                        : _guardar,
                child: _cargando
                    ? const CircularProgressIndicator()
                    : Text(
                        _editando
                            ? 'GUARDAR CAMBIOS'
                            : 'CREAR PRODUCTO',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}