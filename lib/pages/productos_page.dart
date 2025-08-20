import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/productos_provider.dart';
import '../widgets/producto_card.dart';
import '../widgets/carrito_badge.dart';
import '../utils/constants.dart';
import 'producto_detalle_page.dart';

class ProductosPage extends StatefulWidget {
  const ProductosPage({super.key});

  @override
  State<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends State<ProductosPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductosProvider>(context, listen: false).cargarProductos();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.productos),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: const [
          CarritoBadge(),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Container(
            color: Theme.of(context).primaryColor,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: AppStrings.buscarProductos,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: Consumer<ProductosProvider>(
                  builder: (context, provider, child) {
                    return provider.searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        provider.limpiarBusqueda();
                      },
                    )
                        : const SizedBox.shrink();
                  },
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              onChanged: (value) {
                Provider.of<ProductosProvider>(context, listen: false)
                    .buscarProductos(value);
              },
            ),
          ),

          // Lista de productos
          Expanded(
            child: Consumer<ProductosProvider>(
              builder: (context, productosProvider, child) {
                if (productosProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (productosProvider.error != null) {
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
                          AppStrings.errorCargarProductos,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          productosProvider.error!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.subtitleColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => productosProvider.cargarProductos(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }

                if (productosProvider.productos.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: AppColors.subtitleColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppStrings.noProductosEncontrados,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.subtitleColor,
                          ),
                        ),
                        if (productosProvider.searchQuery.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              productosProvider.limpiarBusqueda();
                            },
                            child: const Text('Limpiar búsqueda'),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => productosProvider.refrescarProductos(),
                  child: ListView.builder(
                    itemCount: productosProvider.productos.length,
                    itemBuilder: (context, index) {
                      final producto = productosProvider.productos[index];
                      return ProductoCard(
                        producto: producto,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProductoDetallePage(producto: producto),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}