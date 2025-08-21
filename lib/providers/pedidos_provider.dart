import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../services/pedidos_service.dart';

class PedidosProvider with ChangeNotifier {
  final PedidosService _pedidosService = PedidosService();

  List<Pedido> _pedidos = [];
  bool _isLoading = false;
  bool _isCreatingOrder = false;
  bool _isUpdatingOrder = false; // NUEVO: Para actualizar estado
  String? _error;
  Pedido? _ultimoPedidoCreado;
  String? _stockUpdateMessage;

  // Getters
  List<Pedido> get pedidos => _pedidos;
  bool get isLoading => _isLoading;
  bool get isCreatingOrder => _isCreatingOrder;
  bool get isUpdatingOrder => _isUpdatingOrder; // NUEVO
  String? get error => _error;
  Pedido? get ultimoPedidoCreado => _ultimoPedidoCreado;
  bool get hasPedidos => _pedidos.isNotEmpty;
  String? get stockUpdateMessage => _stockUpdateMessage;

  // Crear un nuevo pedido con manejo de stock
  Future<Map<String, dynamic>> crearPedidoConValidacion(Pedido pedido) async {
    _setCreatingOrder(true);
    _clearError();
    _stockUpdateMessage = null;

    try {
      final resultado = await _pedidosService.crearPedidoConStock(pedido);

      if (resultado['success']) {
        _ultimoPedidoCreado = resultado['pedido'];
        _pedidos.insert(0, _ultimoPedidoCreado!);

        // Guardar mensaje de actualización de stock
        if (resultado['stockActualizado'] != null) {
          _stockUpdateMessage = 'Stock actualizado: ${(resultado['stockActualizado'] as List).length} productos';
        }

        _setCreatingOrder(false);
        return {
          'success': true,
          'mensaje': resultado['mensaje'],
          'pedido': _ultimoPedidoCreado,
        };
      } else {
        _setError(resultado['error']);
        _setCreatingOrder(false);
        return {
          'success': false,
          'error': resultado['error'],
          'detalles': resultado['detalles'],
        };
      }
    } catch (e) {
      final errorMsg = e.toString();
      _setError(errorMsg);
      _setCreatingOrder(false);
      return {
        'success': false,
        'error': errorMsg,
      };
    }
  }

  // NUEVO: Cambiar estado de pedido
  Future<Map<String, dynamic>> cambiarEstadoPedido(String pedidoId, String nuevoEstado) async {
    _setUpdatingOrder(true);
    _clearError();

    try {
      // Si es cancelación, usar el método especial que restaura stock
      if (nuevoEstado.toLowerCase() == 'cancelado') {
        final resultado = await _pedidosService.cancelarPedidoYRestaurarStock(pedidoId);

        if (resultado['success']) {
          // Actualizar la lista local
          _actualizarPedidoLocal(pedidoId, nuevoEstado);
          _setUpdatingOrder(false);

          return {
            'success': true,
            'mensaje': 'Pedido cancelado y stock restaurado exitosamente',
            'stockRestaurado': resultado['stockRestaurado'],
          };
        } else {
          _setError(resultado['error']);
          _setUpdatingOrder(false);
          return {
            'success': false,
            'error': resultado['error'],
          };
        }
      } else {
        // Para otros cambios de estado, usar el método normal
        final pedidoActualizado = await _pedidosService.actualizarEstadoPedido(pedidoId, nuevoEstado);

        // Actualizar la lista local
        final index = _pedidos.indexWhere((p) => p.id == pedidoId);
        if (index >= 0) {
          _pedidos[index] = pedidoActualizado;
        }

        _setUpdatingOrder(false);
        return {
          'success': true,
          'mensaje': 'Estado del pedido actualizado a ${_formatearEstado(nuevoEstado)}',
        };
      }
    } catch (e) {
      final errorMsg = e.toString();
      _setError(errorMsg);
      _setUpdatingOrder(false);
      return {
        'success': false,
        'error': errorMsg,
      };
    }
  }

  // NUEVO: Actualizar pedido en la lista local
  void _actualizarPedidoLocal(String pedidoId, String nuevoEstado) {
    final index = _pedidos.indexWhere((p) => p.id == pedidoId);
    if (index >= 0) {
      final pedidoOriginal = _pedidos[index];
      final pedidoActualizado = Pedido(
        id: pedidoOriginal.id,
        productos: pedidoOriginal.productos,
        total: pedidoOriginal.total,
        estado: nuevoEstado,
        fecha: pedidoOriginal.fecha,
        usuarioId: pedidoOriginal.usuarioId,
        created: pedidoOriginal.created,
        updated: DateTime.now(),
        usuario: pedidoOriginal.usuario,
      );
      _pedidos[index] = pedidoActualizado;
      notifyListeners();
    }
  }

  // NUEVO: Formatear estado para mostrar
  String _formatearEstado(String estado) {
    switch (estado.toLowerCase()) {
      case 'pendiente':
        return 'Pendiente';
      case 'procesando':
        return 'Procesando';
      case 'completado':
        return 'Completado';
      case 'cancelado':
        return 'Cancelado';
      default:
        return estado;
    }
  }

  // Método anterior mantenido para compatibilidad
  Future<bool> crearPedido(Pedido pedido) async {
    final resultado = await crearPedidoConValidacion(pedido);
    return resultado['success'];
  }

  // Cancelar pedido y restaurar stock (método anterior mantenido)
  Future<Map<String, dynamic>> cancelarPedido(String pedidoId) async {
    return await cambiarEstadoPedido(pedidoId, 'cancelado');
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
    _stockUpdateMessage = null;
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

  void _setUpdatingOrder(bool updating) { // NUEVO
    _isUpdatingOrder = updating;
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