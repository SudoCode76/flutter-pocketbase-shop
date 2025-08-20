import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pedidos_provider.dart';
import '../providers/auth_provider.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Pedidos'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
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
                  Text(
                    pedidosProvider.error!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtitleColor,
                    ),
                    textAlign: TextAlign.center,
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
                      return PedidoCard(pedido: pedido);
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
          _buildStatItem('Completados', stats['completado']!, Colors.green),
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
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}