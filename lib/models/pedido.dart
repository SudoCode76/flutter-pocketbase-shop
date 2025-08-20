import 'usuario.dart';

class Pedido {
  final String id;
  final List<Map<String, dynamic>> productos; // Items del carrito en formato JSON
  final double total;
  final String estado; // pendiente, procesando, completado
  final DateTime fecha;
  final String usuarioId;
  final DateTime created;
  final DateTime updated;

  // Usuario relacionado (opcional, para mostrar en UI)
  final Usuario? usuario;

  Pedido({
    required this.id,
    required this.productos,
    required this.total,
    required this.estado,
    required this.fecha,
    required this.usuarioId,
    required this.created,
    required this.updated,
    this.usuario,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id'] ?? '',
      productos: List<Map<String, dynamic>>.from(json['productos'] ?? []),
      total: (json['total'] ?? 0).toDouble(),
      estado: json['estado'] ?? 'pendiente',
      fecha: DateTime.parse(json['fecha']),
      usuarioId: json['usuario_id'] ?? '',
      created: DateTime.parse(json['created']),
      updated: DateTime.parse(json['updated']),
      usuario: json['expand'] != null && json['expand']['usuario_id'] != null
          ? Usuario.fromJson(json['expand']['usuario_id'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productos': productos,
      'total': total,
      'estado': estado,
      'fecha': fecha.toIso8601String(),
      'usuario_id': usuarioId,
      'created': created.toIso8601String(),
      'updated': updated.toIso8601String(),
    };
  }

  // Para crear un nuevo pedido
  Map<String, dynamic> toCreateJson() {
    return {
      'productos': productos,
      'total': total,
      'estado': estado,
      'fecha': fecha.toIso8601String(),
      'usuario_id': usuarioId,
    };
  }

  // Getters útiles
  int get cantidadItems {
    return productos.fold(0, (total, item) => total + (item['cantidad'] as int? ?? 0));
  }

  String get estadoFormatted {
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

  // Crear pedido desde carrito
  factory Pedido.fromCarrito({
    required List<Map<String, dynamic>> productosCarrito,
    required double total,
    required String usuarioId,
    String estado = 'pendiente',
  }) {
    return Pedido(
      id: '',
      productos: productosCarrito,
      total: total,
      estado: estado,
      fecha: DateTime.now(),
      usuarioId: usuarioId,
      created: DateTime.now(),
      updated: DateTime.now(),
    );
  }
}