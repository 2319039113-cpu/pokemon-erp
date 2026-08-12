import 'producto.dart';

class ItemCompra {
  final Producto producto;

  int cantidad;
  double precioUnitario;

  ItemCompra({
    required this.producto,
    required this.cantidad,
    required this.precioUnitario,
  });

  double get subtotal {
    return cantidad *
        precioUnitario;
  }

  Map<String, dynamic> toMap() {
    return {
      'producto_id':
          producto.id,
      'cantidad':
          cantidad,
      'precio_unitario':
          precioUnitario,
    };
  }
}