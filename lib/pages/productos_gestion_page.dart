import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/productos_provider.dart';
import '../widgets/producto_admin_card.dart';
import '../utils/constants.dart';
import 'producto_formulario_page.dart';

class ProductosGestionPage extends StatefulWidget {
  const ProductosGestionPage({super.key});

  @override
  State<ProductosGestionPage> createState() => _ProductosGestionPageState();
}

class _ProductosGestionPageState extends State<ProductosGestionPage> {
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
        title: const Text('Gestión de Productos'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ProductoFormularioPage(),
                ),
              ).then((_) {
                // Refrescar lista después de agregar
                Provider.of<ProductosProvider>(context, listen: false).cargarProductos();
              });
            },
          ),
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
                hintText: 'Buscar productos...',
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

          // Lista de productos para administrar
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
                          'Error al cargar productos',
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
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: AppColors.subtitleColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay productos',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.subtitleColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Agrega tu primer producto para comenzar',
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ProductoFormularioPage(),
                              ),
                            ).then((_) => productosProvider.cargarProductos());
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Agregar Producto'),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => productosProvider.refrescarProductos(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: productosProvider.productos.length,
                    itemBuilder: (context, index) {
                      final producto = productosProvider.productos[index];
                      return ProductoAdminCard(
                        producto: producto,
                        onEdit: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProductoFormularioPage(producto: producto),
                            ),
                          ).then((_) => productosProvider.cargarProductos());
                        },
                        onDelete: () => _confirmarEliminar(context, producto.id, producto.nombre),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const ProductoFormularioPage(),
            ),
          ).then((_) {
            Provider.of<ProductosProvider>(context, listen: false).cargarProductos();
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, String productoId, String nombreProducto) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Eliminar Producto'),
          content: Text('¿Estás seguro de que quieres eliminar "$nombreProducto"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            Consumer<ProductosProvider>(
              builder: (context, provider, child) {
                return TextButton(
                  onPressed: provider.isOperating ? null : () async {
                    final eliminado = await provider.eliminarProducto(productoId);

                    if (context.mounted) {
                      Navigator.of(context).pop();

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            eliminado
                                ? 'Producto eliminado exitosamente'
                                : provider.error ?? 'Error al eliminar producto',
                          ),
                          backgroundColor: eliminado ? Colors.green : Colors.red,
                        ),
                      );
                    }
                  },
                  child: provider.isOperating
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text(
                    'Eliminar',
                    style: TextStyle(color: Colors.red),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}