import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'add_product_view_model.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key, required this.listId});

  final String listId;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();

  String? category;
  String unit = 'Unidades';
  int quantity = 1;

  String selectedEmoji = '🛒';

  static const _emojis = <String>[
    '🛒',
    '🍎',
    '🍌',
    '🍅',
    '🥔',
    '🥕',
    '🥬',
    '🍋',
    '🍊',
    '🧄',
    '🥛',
    '🧀',
    '🧈',
    '🥚',
    '🍞',
    '🍚',
    '🥣',
    '🍝',
    '🫘',
    '🥩',
    '🍗',
    '🐟',
    '💧',
    '☕',
  ];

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

  // Guardar producto y fotografía en Supabase.
  Future<void> saveForm() async {
    if (!formKey.currentState!.validate()) return;

    final viewModel = context.read<AddProductViewModel>();
    final saved = await viewModel.save(
      listId: widget.listId,
      name: nameController.text,
      category: category!,
      quantity: quantity,
      emoji: selectedEmoji,
    );

    if (!mounted || !saved) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto agregado correctamente.')),
    );
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<AddProductViewModel>();
    final saving = viewModel.isSaving;

    return Scaffold(
      appBar: AppBar(title: const Text('Agregar producto')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    child: Text(
                      selectedEmoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Elige un emoji para identificar el producto'),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final emoji in _emojis)
                        ChoiceChip(
                          label: Text(
                            emoji,
                            style: const TextStyle(fontSize: 23),
                          ),
                          selected: selectedEmoji == emoji,
                          tooltip: 'Usar $emoji',
                          onSelected: saving
                              ? null
                              : (_) => setState(() => selectedEmoji = emoji),
                        ),
                    ],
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
                return DropdownMenuItem(value: item, child: Text(item));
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
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                return DropdownMenuItem(value: item, child: Text(item));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => unit = value);
                }
              },
            ),
            if (viewModel.error != null) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text(
                  viewModel.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: saving ? null : saveForm,
                icon: saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_shopping_cart),
                label: Text(
                  saving
                      ? 'Guardando...'
                      : viewModel.error != null
                      ? 'Reintentar'
                      : 'Agregar producto',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
