import 'package:examen_crud_api/models/provider_model.dart';
import 'package:examen_crud_api/services/api_service.dart';
import 'package:flutter/material.dart';

class ProviderFormScreen extends StatefulWidget {
  final ProviderModel? provider;

  const ProviderFormScreen({
    super.key,
    this.provider,
  });

  @override
  State<ProviderFormScreen> createState() => _ProviderFormScreenState();
}

class _ProviderFormScreenState extends State<ProviderFormScreen> {
  final ApiService apiService = ApiService();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  String selectedState = 'Activo';
  bool isLoading = false;

  bool get isEditing => widget.provider != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      nameController.text = widget.provider!.name;
      lastNameController.text = widget.provider!.lastName;
      emailController.text = widget.provider!.email;

      final String apiState = widget.provider!.state.trim().toLowerCase();

      if (apiState == 'inactivo' || apiState == 'inactiva') {
        selectedState = 'Inactivo';
      } else {
        selectedState = 'Activo';
      }
    }
  }

  Future<void> saveProvider() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      if (isEditing) {
        final ProviderModel updatedProvider = ProviderModel(
          id: widget.provider!.id,
          name: nameController.text.trim(),
          lastName: lastNameController.text.trim(),
          email: emailController.text.trim(),
          state: selectedState,
        );

        await apiService.updateProvider(updatedProvider);
      } else {
        await apiService.addProvider(
          name: nameController.text.trim(),
          lastName: lastNameController.text.trim(),
          email: emailController.text.trim(),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Proveedor actualizado correctamente.'
                  : 'Proveedor agregado correctamente.',
            ),
          ),
        );

        Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'No se pudo actualizar el proveedor.'
                  : 'No se pudo agregar el proveedor.',
            ),
          ),
        );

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
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String title = isEditing ? 'Editar proveedor' : 'Agregar proveedor';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Card(
          elevation: 2,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Debes ingresar el nombre.';
                      }

                      if (value.trim().length < 3) {
                        return 'El nombre debe tener al menos 3 caracteres.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: lastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Apellido',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Debes ingresar el apellido.';
                      }

                      if (value.trim().length < 3) {
                        return 'El apellido debe tener al menos 3 caracteres.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      final String email = value?.trim() ?? '';

                      if (email.isEmpty) {
                        return 'Debes ingresar el correo.';
                      }

                      if (!email.contains('@') || !email.contains('.')) {
                        return 'Ingresa un correo válido.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedState,
                    decoration: const InputDecoration(
                      labelText: 'Estado',
                      prefixIcon: Icon(Icons.toggle_on_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Activo',
                        child: Text('Activo'),
                      ),
                      DropdownMenuItem(
                        value: 'Inactivo',
                        child: Text('Inactivo'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedState = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: isLoading ? null : saveProvider,
                      icon: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(
                        isEditing ? 'Guardar cambios' : 'Agregar proveedor',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}