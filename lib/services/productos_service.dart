import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/producto.dart';
import '../utils/constants.dart';
import 'pocketbase_service.dart';

class ProductosService {
  static final ProductosService _instance = ProductosService._internal();
  factory ProductosService() => _instance;
  ProductosService._internal();

  final PocketBaseService _pocketbaseService = PocketBaseService();

  // Obtener todos los productos
  Future<List<Producto>> obtenerProductos() async {
    try {
      final response = await _pocketbaseService.get(ApiConstants.productosEndpoint);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> items = data['items'] ?? [];

        return items.map((item) => Producto.fromJson(item)).toList();
      } else {
        throw Exception('Error al cargar productos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener un producto por ID
  Future<Producto> obtenerProductoPorId(String id) async {
    try {
      final response = await _pocketbaseService.get('${ApiConstants.productosEndpoint}/$id');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Producto.fromJson(data);
      } else {
        throw Exception('Producto no encontrado');
      }
    } catch (e) {
      throw Exception('Error al cargar producto: $e');
    }
  }

  // Crear un nuevo producto
  Future<Producto> crearProducto(ProductoCreate productoData) async {
    try {
      final response = await _pocketbaseService.post(
        ApiConstants.productosEndpoint,
        productoData.toJson(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Producto.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('Error al crear producto: ${errorData['message'] ?? 'Error desconocido'}');
      }
    } catch (e) {
      throw Exception('Error de conexión al crear producto: $e');
    }
  }

  // Actualizar un producto existente
  Future<Producto> actualizarProducto(String id, ProductoUpdate productoData) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConstants.apiUrl}${ApiConstants.productosEndpoint}/$id'),
        headers: {
          'Content-Type': 'application/json',
          if (_pocketbaseService.token != null) 'Authorization': 'Bearer ${_pocketbaseService.token}',
        },
        body: jsonEncode(productoData.toJson()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Producto.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('Error al actualizar producto: ${errorData['message'] ?? 'Error desconocido'}');
      }
    } catch (e) {
      throw Exception('Error de conexión al actualizar producto: $e');
    }
  }

  // NUEVO: Actualizar stock de un producto específico
  Future<Producto> actualizarStock(String id, int nuevoStock) async {
    try {
      final response = await http.patch(
        Uri.parse('${ApiConstants.apiUrl}${ApiConstants.productosEndpoint}/$id'),
        headers: {
          'Content-Type': 'application/json',
          if (_pocketbaseService.token != null) 'Authorization': 'Bearer ${_pocketbaseService.token}',
        },
        body: jsonEncode({'stock': nuevoStock}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Producto.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('Error al actualizar stock: ${errorData['message'] ?? 'Error desconocido'}');
      }
    } catch (e) {
      throw Exception('Error de conexión al actualizar stock: $e');
    }
  }

  // NUEVO: Descontar stock de múltiples productos (para pedidos)
  Future<Map<String, dynamic>> descontarStockProductos(List<Map<String, dynamic>> productosCarrito) async {
    final List<String> errores = [];
    final List<String> exitosos = [];

    try {
      // Verificar stock disponible antes de descontar
      for (final item in productosCarrito) {
        final productoId = item['producto_id'];
        final cantidadADescontar = item['cantidad'] as int;

        try {
          // Obtener producto actual
          final productoActual = await obtenerProductoPorId(productoId);

          // Verificar si hay stock suficiente
          if (productoActual.stock < cantidadADescontar) {
            errores.add('${productoActual.nombre}: Stock insuficiente (disponible: ${productoActual.stock}, solicitado: $cantidadADescontar)');
            continue;
          }

          // Descontar stock
          final nuevoStock = productoActual.stock - cantidadADescontar;
          await actualizarStock(productoId, nuevoStock);
          exitosos.add('${productoActual.nombre}: Stock actualizado (${productoActual.stock} → $nuevoStock)');

        } catch (e) {
          errores.add('Error actualizando ${item['nombre']}: $e');
        }
      }

      return {
        'success': errores.isEmpty,
        'exitosos': exitosos,
        'errores': errores,
        'mensaje': errores.isEmpty
            ? 'Stock actualizado correctamente para ${exitosos.length} productos'
            : 'Error actualizando stock: ${errores.join(', ')}',
      };
    } catch (e) {
      return {
        'success': false,
        'exitosos': exitosos,
        'errores': ['Error general: $e'],
        'mensaje': 'Error al actualizar stock: $e',
      };
    }
  }

  // NUEVO: Restaurar stock (en caso de cancelación de pedido)
  Future<Map<String, dynamic>> restaurarStockProductos(List<Map<String, dynamic>> productosCarrito) async {
    final List<String> errores = [];
    final List<String> exitosos = [];

    try {
      for (final item in productosCarrito) {
        final productoId = item['producto_id'];
        final cantidadARestaurar = item['cantidad'] as int;

        try {
          // Obtener producto actual
          final productoActual = await obtenerProductoPorId(productoId);

          // Restaurar stock
          final nuevoStock = productoActual.stock + cantidadARestaurar;
          await actualizarStock(productoId, nuevoStock);
          exitosos.add('${productoActual.nombre}: Stock restaurado (${productoActual.stock} → $nuevoStock)');

        } catch (e) {
          errores.add('Error restaurando ${item['nombre']}: $e');
        }
      }

      return {
        'success': errores.isEmpty,
        'exitosos': exitosos,
        'errores': errores,
        'mensaje': errores.isEmpty
            ? 'Stock restaurado correctamente para ${exitosos.length} productos'
            : 'Error restaurando stock: ${errores.join(', ')}',
      };
    } catch (e) {
      return {
        'success': false,
        'exitosos': exitosos,
        'errores': ['Error general: $e'],
        'mensaje': 'Error al restaurar stock: $e',
      };
    }
  }

  // Eliminar un producto
  Future<bool> eliminarProducto(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConstants.apiUrl}${ApiConstants.productosEndpoint}/$id'),
        headers: {
          if (_pocketbaseService.token != null) 'Authorization': 'Bearer ${_pocketbaseService.token}',
        },
      );

      if (response.statusCode == 204) {
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('Error al eliminar producto: ${errorData['message'] ?? 'Error desconocido'}');
      }
    } catch (e) {
      throw Exception('Error de conexión al eliminar producto: $e');
    }
  }

  // Buscar productos por nombre
  Future<List<Producto>> buscarProductos(String query) async {
    try {
      final encodedQuery = Uri.encodeComponent('nombre~"$query"');
      final response = await _pocketbaseService.get('${ApiConstants.productosEndpoint}?filter=$encodedQuery');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> items = data['items'] ?? [];

        return items.map((item) => Producto.fromJson(item)).toList();
      } else {
        throw Exception('Error en búsqueda: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}

// Clase para crear productos
class ProductoCreate {
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;

  ProductoCreate({
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.stock,
  });

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
    };
  }
}

// Clase para actualizar productos
class ProductoUpdate {
  final String? nombre;
  final String? descripcion;
  final double? precio;
  final int? stock;

  ProductoUpdate({
    this.nombre,
    this.descripcion,
    this.precio,
    this.stock,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (nombre != null) data['nombre'] = nombre;
    if (descripcion != null) data['descripcion'] = descripcion;
    if (precio != null) data['precio'] = precio;
    if (stock != null) data['stock'] = stock;
    return data;
  }
}