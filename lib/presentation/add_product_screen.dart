import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../data/repository.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({
    super.key,
    required this.listId,
  });

  final String listId;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final ImagePicker picker = ImagePicker();

  String? category;
  String unit = 'Unidades';
  int quantity = 1;
  bool saving = false;

  XFile? selectedImage;
  Uint8List? selectedImageBytes;

  final categories = [
    'Alimentos básicos',
    'Frutas y verduras',
    'Lácteos y carnes',
    'Bebidas',
  ];

  final units = [
    'Unidades',
    'Kilogramos',
    'Gramos',
    'Litros',
    'Mililitros',
    'Paquetes',
  ];

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  // Determinar el tipo de archivo de la fotografía.
  String getImageContentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'jpg':
      case 'jpeg':
      default:
        return 'image/jpeg';
    }
  }

  // Seleccionar fotografía desde cámara o galería.
  Future<void> pickImage(ImageSource source) async {
    try {
      final image = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        selectedImage = image;
        selectedImageBytes = bytes;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo seleccionar la imagen: $error'),
        ),
      );
    }
  }

  // Guardar producto y fotografía en Supabase.
  Future<void> saveForm() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => saving = true);

    try {
      await context.read<NexusRepository>().createProductAndAddToList(
        listId: widget.listId,
        name: nameController.text.trim(),
        category: category!,
        quantity: quantity,

        // Datos de la fotografía seleccionada.
        imageBytes: selectedImageBytes,
        imageFileName: selectedImage?.name,
        imageContentType: selectedImage == null
            ? null
            : getImageContentType(selectedImage!.name),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Producto agregado correctamente.'),
        ),
      );

      context.pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo agregar el producto: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar producto'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 180,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: selectedImageBytes != null
                        ? Image.memory(
                            selectedImageBytes!,
                            fit: BoxFit.cover,
                            width: 180,
                            height: 150,
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined, size: 45),
                              SizedBox(height: 8),
                              Text('Fotografía'),
                              Text(
                                'Selecciona una imagen',
                                style: TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: saving
                            ? null
                            : () => pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Cámara'),
                      ),
                      OutlinedButton.icon(
                        onPressed: saving
                            ? null
                            : () => pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Galería'),
                      ),
                    ],
                  ),
                  if (selectedImage != null)
                    TextButton.icon(
                      onPressed: saving
                          ? null
                          : () {
                              setState(() {
                                selectedImage = null;
                                selectedImageBytes = null;
                              });
                            },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Quitar fotografía'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            TextFormField(
              controller: nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre del producto',
                hintText: 'Ej. Leche',
                prefixIcon: Icon(Icons.shopping_basket_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa el nombre del producto';
                }
                if (value.trim().length < 2) {
                  return 'El nombre debe tener al menos 2 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Categoría',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: categories.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => category = value);
              },
              validator: (value) {
                if (value == null) {
                  return 'Selecciona una categoría';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Cantidad',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  onPressed: quantity > 1
                      ? () => setState(() => quantity--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 25),
                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 25),
                IconButton.filledTonal(
                  onPressed: () => setState(() => quantity++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              initialValue: unit,
              decoration: const InputDecoration(
                labelText: 'Unidad de medida',
                prefixIcon: Icon(Icons.straighten),
              ),
              items: units.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => unit = value);
                }
              },
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: saving ? null : saveForm,
                icon: saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.add_shopping_cart),
                label: Text(
                  saving ? 'Guardando...' : 'Agregar producto',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
