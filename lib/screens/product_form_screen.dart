import 'package:examen_crud_api/models/product.dart';
import 'package:examen_crud_api/services/api_service.dart';
import 'package:flutter/material.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({
    super.key,
    this.product,
  });

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final ApiService apiService = ApiService();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController imageController = TextEditingController();

  String selectedState = 'Activo';
  bool isLoading = false;

  static const String defaultImage =
      'https://emprendepyme.net/wp-content/uploads/2023/03/cualidades-producto-1200x900.jpg';

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      nameController.text = widget.product!.name;
      priceController.text = widget.product!.price.toString();
      imageController.text = widget.product!.image;
      selectedState = widget.product!.state.trim().toLowerCase() == 'inactivo'
          ? 'Inactivo'
          : 'Activo';
    } else {
      imageController.text = defaultImage;
    }
  }

  Future<void> saveProduct() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final int price = int.tryParse(priceController.text.trim()) ?? 0;

    setState(() {
      isLoading = true;
    });

    try {
      if (isEditing) {
        final Product updatedProduct = Product(
          id: widget.product!.id,
          name: nameController.text.trim(),
          price: price,
          image: imageController.text.trim(),
          state: selectedState,
        );

        await apiService.updateProduct(updatedProduct);
      } else {
        await apiService.addProduct(
          name: nameController.text.trim(),
          price: price,
          image: imageController.text.trim(),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Producto actualizado correctamente.'
                  : 'Producto agregado correctamente.',
            ),
          ),
        );

        Navigator.pop(context, true);
      }
    } catch (error) {
      if (mounted) {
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
    priceController.dispose();
    imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String title = isEditing ? 'Editar producto' : 'Agregar producto';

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
                      labelText: 'Nombre del producto',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Debes ingresar el nombre del producto.';
                      }

                      if (value.trim().length < 3) {
                        return 'El nombre debe tener al menos 3 caracteres.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Precio',
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    validator: (value) {
                      final int? price = int.tryParse(value?.trim() ?? '');

                      if (price == null) {
                        return 'Debes ingresar un precio válido.';
                      }

                      if (price <= 0) {
                        return 'El precio debe ser mayor a cero.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: imageController,
                    decoration: const InputDecoration(
                      labelText: 'URL de imagen',
                      prefixIcon: Icon(Icons.image_outlined),
                    ),
                    validator: (value) {
                      final String image = value?.trim() ?? '';

                      if (image.isEmpty) {
                        return 'Debes ingresar una URL de imagen.';
                      }

                      if (!image.startsWith('http')) {
                        return 'La URL debe comenzar con http o https.';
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
                      onPressed: isLoading ? null : saveProduct,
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
                        isEditing ? 'Guardar cambios' : 'Agregar producto',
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