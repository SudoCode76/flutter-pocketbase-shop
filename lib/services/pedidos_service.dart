import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pedido.dart';
import '../utils/constants.dart';
import 'pocketbase_service.dart';

class PedidosService {
  static final PedidosService _instance = PedidosService._internal();
  factory PedidosService() => _instance;
  PedidosService._internal();

  final PocketBaseService _pocketbaseService = PocketBaseService();

  // Crear un nuevo pedido
  Future<Pedido> crearPedido(Pedido pedido) async {
    try {
      final response = await _pocketbaseService.post(
        ApiConstants.pedidosEndpoint,
        pedido.toCreateJson(),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Pedido.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception('Error al crear pedido: ${errorData['message'] ?? 'Error desconocido'}');
      }
    } catch (e) {
      throw Exception('Error de conexión al crear pedido: $e');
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

  // Actualizar estado de un pedido (si tienes permisos de admin)
  Future<Pedido> actualizarEstadoPedido(String pedidoId, String nuevoEstado) async {
    try {
      final response = await _pocketbaseService.post(
        '${ApiConstants.pedidosEndpoint}/$pedidoId',
        {'estado': nuevoEstado},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Pedido.fromJson(data);
      } else {
        throw Exception('Error al actualizar pedido');
      }
    } catch (e) {
      throw Exception('Error de conexión al actualizar pedido: $e');
    }
  }
}