import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pedidos_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/productos_provider.dart';
import '../services/auth_service.dart';
import '../widgets/pedido_card.dart';
import '../utils/constants.dart';

class PedidosHistorialPage extends StatefulWidget {
  const PedidosHistorialPage({super.key});

  @override
  State<PedidosHistorialPage> createState() => _PedidosHistorialPageState();
}

class _PedidosHistorialPageState extends State<PedidosHistorialPage> {
  String _filtroEstado = 'todos';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarPedidos();
    });
  }

  void _cargarPedidos() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final pedidosProvider = Provider.of<PedidosProvider>(context, listen: false);

    if (authProvider.user != null) {
      pedidosProvider.cargarPedidosUsuario(authProvider.user!.id);
    }
  }

  // MEJORADO: Manejar cambio de estado de pedido con mejor error handling
  Future<void> _cambiarEstadoPedido(String pedidoId, String nuevoEstado) async {
    final pedidosProvider = Provider.of<PedidosProvider>(context, listen: false);
    final productosProvider = Provider.of<ProductosProvider>(context, listen: false);

    // Mostrar diálogo de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Text('Actualizando pedido...'),
          ],
        ),
      ),
    );

    try {
      final resultado = await pedidosProvider.cambiarEstadoPedido(pedidoId, nuevoEstado);

      if (mounted) {
        // Cerrar diálogo de carga
        Navigator.of(context).pop();

        if (resultado['success']) {
          // Mostrar mensaje de éxito
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(resultado['mensaje'] ?? 'Estado actualizado'),
              backgroundColor: AppColors.successColor,
              duration: const Duration(seconds: 3),
            ),
          );

          // Si se canceló el pedido (se restauró stock), refrescar productos
          if (nuevoEstado.toLowerCase() == 'cancelado') {
            productosProvider.refrescarProductos();
          }
        } else {
          // Mostrar error detallado
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.error, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Error al actualizar'),
                ],
              ),
              content: SingleChildScrollView(
                child: Text(
                  resultado['error'] ?? 'Error desconocido al actualizar el estado del pedido',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Entendido'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _cargarPedidos(); // Recargar pedidos
                  },
                  child: const Text('Recargar', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        // Cerrar diálogo de carga si aún está abierto
        Navigator.of(context).pop();

        // Mostrar error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error inesperado: $e'),
            backgroundColor: AppColors.errorColor,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Reintentar',
              textColor: Colors.white,
              onPressed: () => _cambiarEstadoPedido(pedidoId, nuevoEstado),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pedidos'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          // Indicador de carga para actualizaciones
          Consumer<PedidosProvider>(
            builder: (context, provider, child) {
              if (provider.isUpdatingOrder) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _filtroEstado = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'todos', child: Text('Todos')),
              const PopupMenuItem(value: 'pendiente', child: Text('Pendientes')),
              const PopupMenuItem(value: 'procesando', child: Text('Procesando')),
              const PopupMenuItem(value: 'completado', child: Text('Completados')),
              const PopupMenuItem(value: 'cancelado', child: Text('Cancelados')),
            ],
          ),
        ],
      ),
      body: Consumer2<PedidosProvider, AuthProvider>(
        builder: (context, pedidosProvider, authProvider, child) {
          if (pedidosProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (pedidosProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.errorColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar pedidos',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      pedidosProvider.error!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.subtitleColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _cargarPedidos,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          // Filtrar pedidos según el estado seleccionado
          final pedidosFiltrados = _filtroEstado == 'todos'
              ? pedidosProvider.pedidos
              : pedidosProvider.getPedidosPorEstado(_filtroEstado);

          if (pedidosFiltrados.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 64,
                    color: AppColors.subtitleColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _filtroEstado == 'todos'
                        ? 'No tienes pedidos aún'
                        : 'No hay pedidos ${_filtroEstado}s',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.subtitleColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Realiza tu primera compra para ver tus pedidos aquí',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.shopping_bag),
                    label: const Text('Ir a Productos'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Estadísticas
              if (pedidosProvider.hasPedidos) _buildEstadisticas(pedidosProvider),

              // Lista de pedidos
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    if (authProvider.user != null) {
                      await pedidosProvider.refrescarPedidos(authProvider.user!.id);
                    }
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: pedidosFiltrados.length,
                    itemBuilder: (context, index) {
                      final pedido = pedidosFiltrados[index];
                      return PedidoCard(
                        pedido: pedido,
                        onEstadoChanged: _cambiarEstadoPedido,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEstadisticas(PedidosProvider pedidosProvider) {
    final stats = pedidosProvider.getEstadisticasPedidos();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Total', stats['total']!, Colors.blue),
          _buildStatItem('Pendientes', stats['pendiente']!, Colors.orange),
          _buildStatItem('Procesando', stats['procesando']!, Colors.blue),
          _buildStatItem('Completados', stats['completado']!, Colors.green),
          _buildStatItem('Cancelados', stats['cancelado']!, Colors.red),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}