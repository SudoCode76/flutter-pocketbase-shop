import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../services/pedidos_service.dart';

class PedidosProvider with ChangeNotifier {
  final PedidosService _pedidosService = PedidosService();

  List<Pedido> _pedidos = [];
  bool _isLoading = false;
  bool _isCreatingOrder = false;
  String? _error;
  Pedido? _ultimoPedidoCreado;

  // Getters
  List<Pedido> get pedidos => _pedidos;
  bool get isLoading => _isLoading;
  bool get isCreatingOrder => _isCreatingOrder;
  String? get error => _error;
  Pedido? get ultimoPedidoCreado => _ultimoPedidoCreado;
  bool get hasPedidos => _pedidos.isNotEmpty;

  // Crear un nuevo pedido
  Future<bool> crearPedido(Pedido pedido) async {
    _setCreatingOrder(true);
    _clearError();

    try {
      final nuevoPedido = await _pedidosService.crearPedido(pedido);
      _ultimoPedidoCreado = nuevoPedido;

      // Agregar al inicio de la lista para mostrarlo primero
      _pedidos.insert(0, nuevoPedido);

      _setCreatingOrder(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setCreatingOrder(false);
      return false;
    }
  }

  // Cargar pedidos del usuario
  Future<void> cargarPedidosUsuario(String usuarioId) async {
    _setLoading(true);
    _clearError();

    try {
      _pedidos = await _pedidosService.obtenerPedidosUsuario(usuarioId);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Refrescar pedidos
  Future<void> refrescarPedidos(String usuarioId) async {
    await cargarPedidosUsuario(usuarioId);
  }

  // Obtener pedido por ID
  Future<Pedido?> obtenerPedidoPorId(String pedidoId) async {
    try {
      return await _pedidosService.obtenerPedidoPorId(pedidoId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Filtrar pedidos por estado
  List<Pedido> getPedidosPorEstado(String estado) {
    return _pedidos.where((pedido) =>
    pedido.estado.toLowerCase() == estado.toLowerCase()).toList();
  }

  // Obtener estadísticas
  Map<String, int> getEstadisticasPedidos() {
    final Map<String, int> stats = {
      'total': _pedidos.length,
      'pendiente': 0,
      'procesando': 0,
      'completado': 0,
      'cancelado': 0,
    };

    for (final pedido in _pedidos) {
      final estado = pedido.estado.toLowerCase();
      stats[estado] = (stats[estado] ?? 0) + 1;
    }

    return stats;
  }

  // Limpiar último pedido creado
  void limpiarUltimoPedido() {
    _ultimoPedidoCreado = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setCreatingOrder(bool creating) {
    _isCreatingOrder = creating;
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