import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../utils/constants.dart';
import '../pages/pedido_detalle_page.dart';

class PedidoCard extends StatelessWidget {
  final Pedido pedido;
  final Function(String pedidoId, String nuevoEstado)? onEstadoChanged;

  const PedidoCard({
    super.key,
    required this.pedido,
    this.onEstadoChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con número de pedido y estado
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Pedido #${pedido.id.substring(0, 8).toUpperCase()}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildEstadoBadge(pedido.estado),
                    if (_puedeModificarEstado(pedido.estado)) ...[
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 20),
                        onSelected: (nuevoEstado) {
                          _mostrarDialogoCambiarEstado(context, nuevoEstado);
                        },
                        itemBuilder: (context) => _buildMenuOpciones(pedido.estado),
                      ),
                    ],
                  ],
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Fecha y hora
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  _formatearFecha(pedido.fecha),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Resumen de productos
            Text(
              '${pedido.cantidadItems} productos',
              style: Theme.of(context).textTheme.bodyMedium,
            ),

            const SizedBox(height: 4),

            // Muestra los primeros productos
            if (pedido.productos.isNotEmpty) ...[
              Text(
                _buildResumenProductos(pedido.productos),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            const SizedBox(height: 12),

            // Total y botones de acción
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: \$${pedido.total.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Botón cancelar (solo si está pendiente)
                    if (pedido.estado.toLowerCase() == 'pendiente') ...[
                      OutlinedButton(
                        onPressed: () => _mostrarDialogoCambiarEstado(context, 'cancelado'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        child: const Text('Cancelar', style: TextStyle(fontSize: 12)),
                      ),
                      const SizedBox(width: 8),
                    ],

                    // Botón ver detalle
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PedidoDetallePage(pedido: pedido),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      child: const Text('Ver Detalle', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstadoBadge(String estado) {
    Color color;
    IconData icon;

    switch (estado.toLowerCase()) {
      case 'pendiente':
        color = Colors.orange;
        icon = Icons.schedule;
        break;
      case 'procesando':
        color = Colors.blue;
        icon = Icons.hourglass_top;
        break;
      case 'completado':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'cancelado':
        color = Colors.red;
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(
            estado.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  bool _puedeModificarEstado(String estadoActual) {
    // Solo se puede modificar si no está completado o cancelado
    return !['completado', 'cancelado'].contains(estadoActual.toLowerCase());
  }

  List<PopupMenuEntry<String>> _buildMenuOpciones(String estadoActual) {
    final opciones = <PopupMenuEntry<String>>[];

    switch (estadoActual.toLowerCase()) {
      case 'pendiente':
        opciones.addAll([
          const PopupMenuItem(
            value: 'procesando',
            child: ListTile(
              leading: Icon(Icons.hourglass_top, color: Colors.blue),
              title: Text('Marcar como Procesando'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const PopupMenuItem(
            value: 'completado',
            child: ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Marcar como Completado'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem(
            value: 'cancelado',
            child: ListTile(
              leading: Icon(Icons.cancel, color: Colors.red),
              title: Text('Cancelar Pedido'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ]);
        break;
      case 'procesando':
        opciones.addAll([
          const PopupMenuItem(
            value: 'completado',
            child: ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Marcar como Completado'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const PopupMenuDivider(),
          const PopupMenuItem(
            value: 'cancelado',
            child: ListTile(
              leading: Icon(Icons.cancel, color: Colors.red),
              title: Text('Cancelar Pedido'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ]);
        break;
    }

    return opciones;
  }

  void _mostrarDialogoCambiarEstado(BuildContext context, String nuevoEstado) {
    final esCanelacion = nuevoEstado == 'cancelado';
    final titulo = esCanelacion ? 'Cancelar Pedido' : 'Cambiar Estado';
    final mensaje = esCanelacion
        ? '¿Estás seguro de que quieres cancelar este pedido? Esta acción restaurará el stock de los productos.'
        : '¿Cambiar el estado del pedido a "${_formatearEstado(nuevoEstado)}"?';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                esCanelacion ? Icons.cancel : Icons.update,
                color: esCanelacion ? Colors.red : Colors.blue,
              ),
              const SizedBox(width: 8),
              Text(titulo),
            ],
          ),
          content: Text(mensaje),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (onEstadoChanged != null) {
                  onEstadoChanged!(pedido.id, nuevoEstado);
                }
              },
              child: Text(
                esCanelacion ? 'Cancelar Pedido' : 'Confirmar',
                style: TextStyle(
                  color: esCanelacion ? Colors.red : Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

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

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  String _buildResumenProductos(List<Map<String, dynamic>> productos) {
    final nombres = productos.take(2).map((p) => p['nombre'] as String).toList();
    String resumen = nombres.join(', ');

    if (productos.length > 2) {
      resumen += ' y ${productos.length - 2} más...';
    }

    return resumen;
  }
}