import 'package:examen_crud_api/models/product.dart';
import 'package:examen_crud_api/screens/product_form_screen.dart';
import 'package:examen_crud_api/services/api_service.dart';
import 'package:flutter/material.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ApiService apiService = ApiService();

  late Future<List<Product>> productsFuture;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  void loadProducts() {
    productsFuture = apiService.getProducts();
  }

  Future<void> refreshProducts() async {
    setState(() {
      loadProducts();
    });
  }

  String formatPrice(int price) {
    return '\$$price';
  }

  void showError(Object error) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Detalle del error'),
          content: SingleChildScrollView(
            child: Text(error.toString()),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  void showProductDetail(Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Detalle de producto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow(label: 'ID', value: product.id.toString()),
              _DetailRow(label: 'Nombre', value: product.name),
              _DetailRow(label: 'Precio', value: formatPrice(product.price)),
              _DetailRow(label: 'Estado', value: product.state),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Imagen:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SelectableText(
                product.image,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> openProductForm({Product? product}) async {
    final bool? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormScreen(product: product),
      ),
    );

    if (result == true) {
      refreshProducts();
    }
  }

  Future<void> confirmDelete(Product product) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar producto'),
          content: Text('¿Deseas eliminar el producto "${product.name}"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      try {
        await apiService.deleteProduct(product.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Producto eliminado correctamente.')),
          );
          refreshProducts();
        }
      } catch (error) {
        if (mounted) {
          showError(error);
        }
      }
    }
  }

  Widget buildProductCard(Product product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            product.image,
            width: 52,
            height: 52,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 52,
                height: 52,
                color: const Color(0xFFE3F2FD),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: Color(0xFF1565C0),
                ),
              );
            },
          ),
        ),
        title: Text(
          product.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text('${formatPrice(product.price)} · ${product.state}'),
        onTap: () {
          showProductDetail(product);
        },
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'view') {
              showProductDetail(product);
            } else if (value == 'edit') {
              openProductForm(product: product);
            } else if (value == 'delete') {
              confirmDelete(product);
            }
          },
          itemBuilder: (context) {
            return const [
              PopupMenuItem(
                value: 'view',
                child: Text('Ver detalle'),
              ),
              PopupMenuItem(
                value: 'edit',
                child: Text('Editar'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('Eliminar'),
              ),
            ];
          },
        ),
      ),
    );
  }

  Widget buildBody() {
    return FutureBuilder<List<Product>>(
      future: productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No se pudieron cargar los productos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: refreshProducts,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final List<Product> products = snapshot.data ?? [];

        if (products.isEmpty) {
          return const Center(
            child: Text('No hay productos registrados.'),
          );
        }

        return RefreshIndicator(
          onRefresh: refreshProducts,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              return buildProductCard(products[index]);
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
      ),
      body: buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          openProductForm();
        },
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}