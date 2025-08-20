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