import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/productos_service.dart';

class ProductosProvider with ChangeNotifier {
  final ProductosService _productosService = ProductosService();

  List<Producto> _productos = [];
  List<Producto> _productosFiltrados = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';

  // Getters
  List<Producto> get productos => _productosFiltrados;
  bool get isLoading => _isLoading;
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

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}