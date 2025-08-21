import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/productos_service.dart';

class ProductosProvider with ChangeNotifier {
  final ProductosService _productosService = ProductosService();

  List<Producto> _productos = [];
  List<Producto> _productosFiltrados = [];
  bool _isLoading = false;
  bool _isOperating = false; // Para operaciones CRUD
  String? _error;
  String _searchQuery = '';

  // Getters
  List<Producto> get productos => _productosFiltrados;
  bool get isLoading => _isLoading;
  bool get isOperating => _isOperating;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  bool get hasProductos => _productos.isNotEmpty;

  // Cargar productos
  Future<void> cargarProductos() async {
    _setLoading(true);
    _clearError();

    try {
      _productos = await _productosService.obtenerProductos();
      _aplicarFiltros();
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // NUEVO: Actualizar stock local después de un pedido
  void actualizarStockLocal(List<Map<String, dynamic>> productosCarrito) {
    for (final item in productosCarrito) {
      final productoId = item['producto_id'];
      final cantidadDescontada = item['cantidad'] as int;

      final index = _productos.indexWhere((p) => p.id == productoId);
      if (index >= 0) {
        final productoActual = _productos[index];
        final nuevoStock = productoActual.stock - cantidadDescontada;

        // Crear nuevo producto con stock actualizado
        final productoActualizado = Producto(
          id: productoActual.id,
          nombre: productoActual.nombre,
          descripcion: productoActual.descripcion,
          precio: productoActual.precio,
          stock: nuevoStock >= 0 ? nuevoStock : 0, // Evitar stock negativo
          created: productoActual.created,
          updated: DateTime.now(),
        );

        _productos[index] = productoActualizado;
      }
    }

    _aplicarFiltros();
  }

  // Crear producto
  Future<bool> crearProducto(ProductoCreate productoData) async {
    _setOperating(true);
    _clearError();

    try {
      final nuevoProducto = await _productosService.crearProducto(productoData);
      _productos.insert(0, nuevoProducto);
      _aplicarFiltros();
      _setOperating(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setOperating(false);
      return false;
    }
  }

  // Actualizar producto
  Future<bool> actualizarProducto(String id, ProductoUpdate productoData) async {
    _setOperating(true);
    _clearError();

    try {
      final productoActualizado = await _productosService.actualizarProducto(id, productoData);
      final index = _productos.indexWhere((p) => p.id == id);
      if (index != -1) {
        _productos[index] = productoActualizado;
        _aplicarFiltros();
      }
      _setOperating(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setOperating(false);
      return false;
    }
  }

  // Eliminar producto
  Future<bool> eliminarProducto(String id) async {
    _setOperating(true);
    _clearError();

    try {
      final eliminado = await _productosService.eliminarProducto(id);
      if (eliminado) {
        _productos.removeWhere((p) => p.id == id);
        _aplicarFiltros();
      }
      _setOperating(false);
      return eliminado;
    } catch (e) {
      _setError(e.toString());
      _setOperating(false);
      return false;
    }
  }

  // Buscar productos
  void buscarProductos(String query) {
    _searchQuery = query;
    _aplicarFiltros();
  }

  // Limpiar búsqueda
  void limpiarBusqueda() {
    _searchQuery = '';
    _aplicarFiltros();
  }

  // Refrescar productos
  Future<void> refrescarProductos() async {
    await cargarProductos();
  }

  // Obtener producto por ID
  Producto? obtenerProductoPorId(String id) {
    try {
      return _productos.firstWhere((producto) => producto.id == id);
    } catch (e) {
      return null;
    }
  }

  // Aplicar filtros de búsqueda
  void _aplicarFiltros() {
    if (_searchQuery.isEmpty) {
      _productosFiltrados = List.from(_productos);
    } else {
      _productosFiltrados = _productos.where((producto) {
        return producto.nombre.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            producto.descripcion.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setOperating(bool operating) {
    _isOperating = operating;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}