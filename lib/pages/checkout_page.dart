import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/carrito_provider.dart';
import '../providers/pedidos_provider.dart';
import '../providers/auth_provider.dart';
import '../models/pedido.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';
import 'pedido_confirmacion_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _notasController = TextEditingController();
  bool _aceptaTerminos = false;

  @override
  void dispose() {
    _notasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmar Pedido'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer3<CarritoProvider, PedidosProvider, AuthProvider>(
        builder: (context, carritoProvider, pedidosProvider, authProvider, child) {
          if (carritoProvider.isEmpty) {
            return const Center(
              child: Text('No hay productos en el carrito'),
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // NUEVO: Advertencia sobre stock
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.blue, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Al confirmar el pedido, se descontará automáticamente el stock de los productos.',
                                  style: TextStyle(
                                    color: Colors.blue[800],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Resumen del pedido
                        _buildResumenPedido(carritoProvider),

                        const SizedBox(height: 24),

                        // Información del usuario
                        _buildInformacionUsuario(authProvider),

                        const SizedBox(height: 24),

                        // Notas adicionales
                        _buildNotasAdicionales(),

                        const SizedBox(height: 24),

                        // Términos y condiciones
                        _buildTerminosCondiciones(),
                      ],
                    ),
                  ),
                ),
              ),

              // Botón de confirmar pedido
              _buildBotonConfirmar(context, carritoProvider, pedidosProvider, authProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildResumenPedido(CarritoProvider carritoProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen del Pedido',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            ...carritoProvider.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${item.producto.nombre} x${item.cantidad}'),
                        Text(
                          'Stock disponible: ${item.producto.stock}',
                          style: TextStyle(
                            fontSize: 12,
                            color: item.producto.stock >= item.cantidad
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${item.subtotal.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )).toList(),

            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total (${carritoProvider.cantidadItems} items)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${carritoProvider.total.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformacionUsuario(AuthProvider authProvider) {
    final user = authProvider.user;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información del Usuario',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            ListTile(
              leading: const Icon(Icons.person),
              title: Text(user?.name ?? 'Usuario'),
              subtitle: Text(user?.email ?? ''),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotasAdicionales() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notas Adicionales (Opcional)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            TextFormField(
              controller: _notasController,
              decoration: const InputDecoration(
                hintText: 'Instrucciones especiales, comentarios...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              maxLength: 200,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTerminosCondiciones() {
    return CheckboxListTile(
      value: _aceptaTerminos,
      onChanged: (value) {
        setState(() {
          _aceptaTerminos = value ?? false;
        });
      },
      title: const Text('Acepto los términos y condiciones'),
      subtitle: const Text('Es necesario aceptar para continuar'),
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Widget _buildBotonConfirmar(
      BuildContext context,
      CarritoProvider carritoProvider,
      PedidosProvider pedidosProvider,
      AuthProvider authProvider,
      ) {
    // Verificar si algún producto no tiene stock suficiente
    final stockInsuficiente = carritoProvider.items.any(
            (item) => item.producto.stock < item.cantidad
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Advertencia de stock insuficiente
          if (stockInsuficiente) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Algunos productos no tienen stock suficiente. Revisa tu carrito.',
                      style: TextStyle(
                        color: Colors.red[800],
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: (_aceptaTerminos && !pedidosProvider.isCreatingOrder && !stockInsuficiente)
                  ? () => _confirmarPedido(context, carritoProvider, pedidosProvider, authProvider)
                  : null,
              icon: pedidosProvider.isCreatingOrder
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.check_circle),
              label: Text(
                pedidosProvider.isCreatingOrder
                    ? 'Procesando...'
                    : stockInsuficiente
                    ? 'Stock Insuficiente'
                    : 'Confirmar Pedido',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: stockInsuficiente ? Colors.grey : null,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarPedido(
      BuildContext context,
      CarritoProvider carritoProvider,
      PedidosProvider pedidosProvider,
      AuthProvider authProvider,
      ) async {
    if (!_formKey.currentState!.validate()) return;

    try {
      // Crear el pedido con validación de stock
      final pedido = Pedido.fromCarrito(
        productosCarrito: carritoProvider.prepararParaPedido(),
        total: carritoProvider.total,
        usuarioId: authProvider.user!.id,
      );

      final resultado = await pedidosProvider.crearPedidoConValidacion(pedido);

      if (mounted) {
        if (resultado['success']) {
          // Limpiar carrito
          carritoProvider.limpiarCarrito();

          // Mostrar mensaje de éxito con información de stock
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(resultado['mensaje'] ?? 'Pedido creado exitosamente'),
              backgroundColor: AppColors.successColor,
              duration: const Duration(seconds: 3),
            ),
          );

          // Navegar a página de confirmación
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => PedidoConfirmacionPage(
                pedido: pedidosProvider.ultimoPedidoCreado!,
              ),
            ),
          );
        } else {
          // Mostrar error específico
          String errorMessage = resultado['error'] ?? 'Error al crear el pedido';

          // Si hay detalles específicos de stock, mostrarlos
          if (resultado['detalles'] != null) {
            final detalles = resultado['detalles'] as List;
            errorMessage += '\n\nDetalles:\n${detalles.join('\n')}';
          }

          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Error al procesar pedido'),
              content: SingleChildScrollView(
                child: Text(errorMessage),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Entendido'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error inesperado: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}