import 'package:examen_crud_api/models/provider_model.dart';
import 'package:examen_crud_api/screens/provider_form_screen.dart';
import 'package:examen_crud_api/services/api_service.dart';
import 'package:flutter/material.dart';

class ProvidersScreen extends StatefulWidget {
  const ProvidersScreen({super.key});

  @override
  State<ProvidersScreen> createState() => _ProvidersScreenState();
}

class _ProvidersScreenState extends State<ProvidersScreen> {
  final ApiService apiService = ApiService();

  late Future<List<ProviderModel>> providersFuture;

  @override
  void initState() {
    super.initState();
    loadProviders();
  }

  void loadProviders() {
    providersFuture = apiService.getProviders();
  }

  Future<void> refreshProviders() async {
    setState(() {
      loadProviders();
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

  void showProviderDetail(ProviderModel provider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Detalle de proveedor'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DetailRow(label: 'ID', value: provider.id.toString()),
              _DetailRow(label: 'Nombre', value: provider.name),
              _DetailRow(label: 'Apellido', value: provider.lastName),
              _DetailRow(label: 'Correo', value: provider.email),
              _DetailRow(label: 'Estado', value: provider.state),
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

  Future<void> openProviderForm({ProviderModel? provider}) async {
    final bool? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProviderFormScreen(provider: provider),
      ),
    );

    if (result == true) {
      refreshProviders();
    }
  }

  Future<void> confirmDelete(ProviderModel provider) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar proveedor'),
          content: Text(
            '¿Deseas eliminar a "${provider.name} ${provider.lastName}"?',
          ),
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
        await apiService.deleteProvider(provider.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Proveedor eliminado correctamente.')),
          );
          refreshProviders();
        }
      } catch (error) {
        if (mounted) {
          showError(error);
        }
      }
    }
  }

  Widget buildProviderCard(ProviderModel provider) {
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
            Icons.local_shipping_outlined,
            color: Color(0xFF1565C0),
          ),
        ),
        title: Text(
          '${provider.name} ${provider.lastName}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(provider.email),
        onTap: () {
          showProviderDetail(provider);
        },
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'view') {
              showProviderDetail(provider);
            } else if (value == 'edit') {
              openProviderForm(provider: provider);
            } else if (value == 'delete') {
              confirmDelete(provider);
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
    return FutureBuilder<List<ProviderModel>>(
      future: providersFuture,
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
                    'No se pudieron cargar los proveedores.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: refreshProviders,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final List<ProviderModel> providers = snapshot.data ?? [];

        if (providers.isEmpty) {
          return const Center(
            child: Text('No hay proveedores registrados.'),
          );
        }

        return RefreshIndicator(
          onRefresh: refreshProviders,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: providers.length,
            itemBuilder: (context, index) {
              return buildProviderCard(providers[index]);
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
        title: const Text('Proveedores'),
      ),
      body: buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          openProviderForm();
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