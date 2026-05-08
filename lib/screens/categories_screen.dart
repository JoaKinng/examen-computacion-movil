import 'package:examen_crud_api/models/category.dart';
import 'package:examen_crud_api/screens/category_form_screen.dart';
import 'package:examen_crud_api/services/api_service.dart';
import 'package:flutter/material.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService apiService = ApiService();

  late Future<List<Category>> categoriesFuture;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  void loadCategories() {
    categoriesFuture = apiService.getCategories();
  }

  Future<void> refreshCategories() async {
    setState(() {
      loadCategories();
    });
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

  void showCategoryDetail(Category category) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Detalle de categoría'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow(label: 'ID', value: category.id.toString()),
              _DetailRow(label: 'Nombre', value: category.name),
              _DetailRow(label: 'Estado', value: category.state),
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

  Future<void> openCategoryForm({Category? category}) async {
    final bool? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryFormScreen(category: category),
      ),
    );

    if (result == true) {
      refreshCategories();
    }
  }

  Future<void> confirmDelete(Category category) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar categoría'),
          content: Text('¿Deseas eliminar la categoría "${category.name}"?'),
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
        await apiService.deleteCategory(category.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Categoría eliminada correctamente.')),
          );
          refreshCategories();
        }
      } catch (error) {
        if (mounted) {
          showError(error);
        }
      }
    }
  }

  Widget buildCategoryCard(Category category) {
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
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFE3F2FD),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.category_outlined,
            color: Color(0xFF1565C0),
          ),
        ),
        title: Text(
          category.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text('Estado: ${category.state}'),
        onTap: () {
          showCategoryDetail(category);
        },
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'view') {
              showCategoryDetail(category);
            } else if (value == 'edit') {
              openCategoryForm(category: category);
            } else if (value == 'delete') {
              confirmDelete(category);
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
    return FutureBuilder<List<Category>>(
      future: categoriesFuture,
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
                    'No se pudieron cargar las categorías.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: refreshCategories,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final List<Category> categories = snapshot.data ?? [];

        if (categories.isEmpty) {
          return const Center(
            child: Text('No hay categorías registradas.'),
          );
        }

        return RefreshIndicator(
          onRefresh: refreshCategories,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return buildCategoryCard(categories[index]);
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
        title: const Text('Categorías'),
      ),
      body: buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          openCategoryForm();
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