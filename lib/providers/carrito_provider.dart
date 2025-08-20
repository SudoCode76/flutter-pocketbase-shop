import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/producto.dart';
import '../models/item_carrito.dart';

class CarritoProvider with ChangeNotifier {
  List<ItemCarrito> _items = [];
  static const String _carritoKey = 'carrito_items';

  // Getters
  List<ItemCarrito> get items => _items;
  int get cantidadItems => _items.fold(0, (total, item) => total + item.cantidad);
  double get total => _items.fold(0.0, (total, item) => total + item.subtotal);
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  // Inicializar carrito (cargar desde almacenamiento local)
  Future<void> inicializar() async {
    await _cargarCarritoLocal();
  }

  // Agregar producto al carrito
  void agregarProducto(Producto producto, {int cantidad = 1}) {
    // Verificar stock disponible
    if (producto.stock < cantidad) {
      throw Exception('Stock insuficiente. Disponible: ${producto.stock}');
    }

    // Buscar si el producto ya está en el carrito
    final index = _items.indexWhere((item) => item.producto.id == producto.id);

    if (index >= 0) {
      // Si ya existe, aumentar cantidad
      final nuevaCantidad = _items[index].cantidad + cantidad;
      if (nuevaCantidad > producto.stock) {
        throw Exception('Stock insuficiente. Disponible: ${producto.stock}');
      }
      _items[index].cantidad = nuevaCantidad;
    } else {
      // Si no existe, agregar nuevo item
      _items.add(ItemCarrito(producto: producto, cantidad: cantidad));
    }

    _guardarCarritoLocal();
    notifyListeners();
  }

  // Quitar producto del carrito
  void quitarProducto(String productoId) {
    _items.removeWhere((item) => item.producto.id == productoId);
    _guardarCarritoLocal();
    notifyListeners();
  }

  // Actualizar cantidad de un producto
  void actualizarCantidad(String productoId, int nuevaCantidad) {
    if (nuevaCantidad <= 0) {
      quitarProducto(productoId);
      return;
    }

    final index = _items.indexWhere((item) => item.producto.id == productoId);
    if (index >= 0) {
      final producto = _items[index].producto;
      if (nuevaCantidad > producto.stock) {
        throw Exception('Stock insuficiente. Disponible: ${producto.stock}');
      }
      _items[index].cantidad = nuevaCantidad;
      _guardarCarritoLocal();
      notifyListeners();
    }
  }

  // Incrementar cantidad
  void incrementarCantidad(String productoId) {
    final index = _items.indexWhere((item) => item.producto.id == productoId);
    if (index >= 0) {
      final item = _items[index];
      if (item.cantidad < item.producto.stock) {
        item.cantidad++;
        _guardarCarritoLocal();
        notifyListeners();
      } else {
        throw Exception('Stock insuficiente');
      }
    }
  }

  // Decrementar cantidad
  void decrementarCantidad(String productoId) {
    final index = _items.indexWhere((item) => item.producto.id == productoId);
    if (index >= 0) {
      if (_items[index].cantidad > 1) {
        _items[index].cantidad--;
        _guardarCarritoLocal();
        notifyListeners();
      } else {
        quitarProducto(productoId);
      }
    }
  }

  // Limpiar carrito completo
  void limpiarCarrito() {
    _items.clear();
    _guardarCarritoLocal();
    notifyListeners();
  }

  // Verificar si un producto está en el carrito
  bool contieneProducto(String productoId) {
    return _items.any((item) => item.producto.id == productoId);
  }

  // Obtener cantidad de un producto específico en el carrito
  int getCantidadProducto(String productoId) {
    final index = _items.indexWhere((item) => item.producto.id == productoId);
    return index >= 0 ? _items[index].cantidad : 0;
  }

  // Obtener item del carrito por producto ID
  ItemCarrito? getItemCarrito(String productoId) {
    try {
      return _items.firstWhere((item) => item.producto.id == productoId);
    } catch (e) {
      return null;
    }
  }

  // Preparar datos para enviar al pedido
  List<Map<String, dynamic>> prepararParaPedido() {
    return _items.map((item) => item.toJson()).toList();
  }

  // Guardar carrito en almacenamiento local
  Future<void> _guardarCarritoLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final carritoJson = _items.map((item) => {
        'producto': item.producto.toJson(),
        'cantidad': item.cantidad,
      }).toList();

      await prefs.setString(_carritoKey, jsonEncode(carritoJson));
    } catch (e) {
      debugPrint('Error guardando carrito: $e');
    }
  }

  // Cargar carrito desde almacenamiento local
  Future<void> _cargarCarritoLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final carritoString = prefs.getString(_carritoKey);

      if (carritoString != null) {
        final carritoJson = jsonDecode(carritoString) as List;
        _items = carritoJson.map((item) {
          final producto = Producto.fromJson(item['producto']);
          final cantidad = item['cantidad'] as int;
          return ItemCarrito(producto: producto, cantidad: cantidad);
        }).toList();

        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error cargando carrito: $e');
      _items = [];
    }
  }
}