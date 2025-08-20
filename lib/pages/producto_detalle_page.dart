import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../utils/constants.dart';

class ProductoDetallePage extends StatelessWidget {
  final Producto producto;

  const ProductoDetallePage({
    super.key,
    required this.producto,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(producto.nombre),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Precio principal
            Center(
              child: Text(
                '\$${producto.precio.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Información del stock
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  producto.stock > 0 ? Icons.check_circle : Icons.error,
                  color: producto.stock > 0 ? AppColors.successColor : AppColors.errorColor,
                ),
                const SizedBox(width: 8),
                Text(
                  producto.stock > 0
                      ? '${AppStrings.stock}: ${producto.stock} disponibles'
                      : AppStrings.sinStock,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: producto.stock > 0 ? AppColors.successColor : AppColors.errorColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Descripción
            Text(
              'Descripción',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              producto.descripcion,
              style: Theme.of(context).textTheme.bodyLarge,
            ),

            const SizedBox(height: 32),

            // Botón agregar al carrito
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: producto.stock > 0 ? () {
                  // TODO: Implementar agregar al carrito
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${producto.nombre} agregado al carrito'),
                      backgroundColor: AppColors.successColor,
                    ),
                  );
                } : null,
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text(AppStrings.agregarCarrito),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}