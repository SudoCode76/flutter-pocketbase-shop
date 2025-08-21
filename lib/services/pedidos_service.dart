import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pedido.dart';
import '../utils/constants.dart';
import 'pocketbase_service.dart';
import 'productos_service.dart';

class PedidosService {
  static final PedidosService _instance = PedidosService._internal();
  factory PedidosService() => _instance;
  PedidosService._internal();

  final PocketBaseService _pocketbaseService = PocketBaseService();
  final ProductosService _productosService = ProductosService();

  // Crear un nuevo pedido con descuento de stock
  Future<Map<String, dynamic>> crearPedidoConStock(Pedido pedido) async {
    try {
      // PASO 1: Verificar y descontar stock ANTES de crear el pedido
      final resultadoStock = await _productosService.descontarStockProductos(pedido.productos);

      if (!resultadoStock['success']) {
        return {
          'success': false,
          'error': resultadoStock['mensaje'],
          'detalles': resultadoStock['errores'],
        };
      }

      // PASO 2: Si el stock se descontó correctamente, crear el pedido
      try {
        final response = await _pocketbaseService.post(
          ApiConstants.pedidosEndpoint,
          pedido.toCreateJson(),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final pedidoCreado = Pedido.fromJson(data);

          return {
            'success': true,
            'pedido': pedidoCreado,
            'mensaje': 'Pedido creado exitosamente',
            'stockActualizado': resultadoStock['exitosos'],
          };
        } else {
          // Si falla crear el pedido, restaurar el stock
          await _productosService.restaurarStockProductos(pedido.productos);

          final errorData = jsonDecode(response.body);
          return {
            'success': false,
            'error': 'Error al crear pedido: ${errorData['message'] ?? 'Error desconocido'}',
          };
        }
      } catch (e) {
        // Si hay error, restaurar el stock
        await _productosService.restaurarStockProductos(pedido.productos);

        return {
          'success': false,
          'error': 'Error de conexión al crear pedido: $e',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error procesando el pedido: $e',
      };
    }
  }

  // Método anterior mantenido para compatibilidad
  Future<Pedido> crearPedido(Pedido pedido) async {
    final resultado = await crearPedidoConStock(pedido);

    if (resultado['success']) {
      return resultado['pedido'];
    } else {
      throw Exception(resultado['error']);
    }
  }

  // Obtener pedidos del usuario actual
  Future<List<Pedido>> obtenerPedidosUsuario(String usuarioId) async {
    try {
      final filter = Uri.encodeComponent('usuario_id="$usuarioId"');
      final sort = Uri.encodeComponent('-created');
      final endpoint = '${ApiConstants.pedidosEndpoint}?filter=$filter&sort=$sort&expand=usuario_id';

      final response = await _pocketbaseService.get(endpoint);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> items = data['items'] ?? [];

        return items.map((item) => Pedido.fromJson(item)).toList();
      } else {
        throw Exception('Error al cargar pedidos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión al cargar pedidos: $e');
    }
  }

  // Obtener un pedido específico por ID
  Future<Pedido> obtenerPedidoPorId(String pedidoId) async {
    try {
      final response = await _pocketbaseService.get('${ApiConstants.pedidosEndpoint}/$pedidoId?expand=usuario_id');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Pedido.fromJson(data);
      } else {
        throw Exception('Pedido no encontrado');
      }
    } catch (e) {
      throw Exception('Error al cargar pedido: $e');
    }
  }

  // CORREGIDO: Actualizar estado de un pedido usando el servicio
  Future<Pedido> actualizarEstadoPedido(String pedidoId, String nuevoEstado) async {
    try {
      final response = await _pocketbaseService.patch(
        '${ApiConstants.pedidosEndpoint}/$pedidoId',
        {'estado': nuevoEstado},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Pedido.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('Error al actualizar pedido: ${errorData['message'] ?? 'Error desconocido'}');
      }
    } catch (e) {
      throw Exception('Error de conexión al actualizar pedido: $e');
    }
  }

  // CORREGIDO: Cancelar pedido y restaurar stock usando el servicio
  Future<Map<String, dynamic>> cancelarPedidoYRestaurarStock(String pedidoId) async {
    try {
      // Primero obtener el pedido para tener los productos
      final pedido = await obtenerPedidoPorId(pedidoId);

      // Actualizar estado del pedido a cancelado
      final response = await _pocketbaseService.patch(
        '${ApiConstants.pedidosEndpoint}/$pedidoId',
        {'estado': 'cancelado'},
      );

      if (response.statusCode == 200) {
        // Restaurar stock
        final resultadoStock = await _productosService.restaurarStockProductos(pedido.productos);

        return {
          'success': true,
          'mensaje': 'Pedido cancelado y stock restaurado',
          'stockRestaurado': resultadoStock['exitosos'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'error': 'Error al cancelar pedido: ${errorData['message'] ?? 'Error desconocido'}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error al cancelar pedido: $e',
      };
    }
  }
}