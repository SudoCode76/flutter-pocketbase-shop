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
                    child: Text('${item.producto.nombre} x${item.cantidad}'),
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
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _aceptaTerminos && !pedidosProvider.isCreatingOrder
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
            pedidosProvider.isCreatingOrder ? 'Procesando...' : 'Confirmar Pedido',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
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
      // Crear el pedido
      final pedido = Pedido.fromCarrito(
        productosCarrito: carritoProvider.prepararParaPedido(),
        total: carritoProvider.total,
        usuarioId: authProvider.user!.id,
      );

      final exito = await pedidosProvider.crearPedido(pedido);

      if (mounted) {
        if (exito) {
          // Limpiar carrito
          carritoProvider.limpiarCarrito();

          // Navegar a página de confirmación
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => PedidoConfirmacionPage(
                pedido: pedidosProvider.ultimoPedidoCreado!,
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(pedidosProvider.error ?? 'Error al crear el pedido'),
              backgroundColor: Colors.red,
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