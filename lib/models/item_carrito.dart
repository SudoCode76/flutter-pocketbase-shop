import 'producto.dart';

class ItemCarrito {
  final Producto producto;
  int cantidad;

  ItemCarrito({
    required this.producto,
    this.cantidad = 1,
  });

  double get subtotal => producto.precio * cantidad;

  Map<String, dynamic> toJson() {
    return {
      'producto_id': producto.id,
      'nombre': producto.nombre,
      'precio': producto.precio,
      'cantidad': cantidad,
    };
  }

  factory ItemCarrito.fromJson(Map<String, dynamic> json, Producto producto) {
    return ItemCarrito(
      producto: producto,
      cantidad: json['cantidad'] ?? 1,
    );
  }
}