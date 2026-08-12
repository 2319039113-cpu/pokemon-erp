import 'producto.dart';

class ItemVenta {
  final Producto producto;

  int cantidad;

  double precioUnitario;
  double descuento;

  ItemVenta({
    required this.producto,
    required this.cantidad,
    required this.precioUnitario,
    this.descuento = 0,
  });

  double get subtotal {
    return (cantidad * precioUnitario) -
        descuento;
  }

  Map<String, dynamic> toMap() {
    return {
      'producto_id':
          producto.id,

      'cantidad':
          cantidad,

      'precio_unitario':
          precioUnitario,

      'descuento':
          descuento,
    };
  }
}