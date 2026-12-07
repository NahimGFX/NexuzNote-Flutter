import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'list_detail_view_model.dart';

class ListDetailScreen extends StatefulWidget {
  const ListDetailScreen({
    super.key,
    required this.listId,
    required this.listName,
  });

  final String listId;
  final String listName;

  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends State<ListDetailScreen> {
  Future<void> _load() {
    return context.read<ListDetailViewModel>().load(widget.listId);
  }

  Future<void> _openAddProduct() async {
    final result = await context.push('/add-product', extra: widget.listId);

    if (result == true && mounted) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ListDetailViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.listName)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddProduct,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: vm.loading
            ? const Center(child: CircularProgressIndicator())
            : vm.error != null
            ? ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(Icons.cloud_off),
                        Text('Error: ${vm.error}'),
                        TextButton(
                          onPressed: _load,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            : vm.items.isEmpty
            ? ListView(
                children: const [
                  SizedBox(
                    height: 240,
                    child: Center(
                      child: Text('Esta lista aún no tiene productos.'),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                itemCount: vm.items.length,
                itemBuilder: (context, index) {
                  final item = vm.items[index];
                  final routeContext = context;
                  final viewModel = context.read<ListDetailViewModel>();
                  final messenger = ScaffoldMessenger.of(context);

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: ListTile(
                      leading: Checkbox(
                        value: item.purchased,
                        onChanged: (value) async {
                          try {
                            await viewModel.markPurchased(
                              widget.listId,
                              item.id,
                              value ?? false,
                            );
                          } catch (error) {
                            if (mounted) {
                              messenger.showSnackBar(
                                SnackBar(content: Text(error.toString())),
                              );
                            }
                          }
                        },
                      ),
                      title: Text(
                        item.productName,
                        style: TextStyle(
                          decoration: item.purchased
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      subtitle: Text('Cantidad: ${item.quantity}'),
                      trailing: PopupMenuButton<String>(
                        tooltip: 'Opciones del producto',
                        onSelected: (option) async {
                          if (option == 'edit') {
                            final controller = TextEditingController(
                              text: item.quantity.toString(),
                            );

                            final newQuantity = await showDialog<int>(
                              context: routeContext,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Editar cantidad'),
                                content: TextField(
                                  controller: controller,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Nueva cantidad',
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext),
                                    child: const Text('Cancelar'),
                                  ),
                                  FilledButton(
                                    onPressed: () {
                                      final value = int.tryParse(
                                        controller.text,
                                      );
                                      if (value != null && value > 0) {
                                        Navigator.pop(dialogContext, value);
                                      }
                                    },
                                    child: const Text('Guardar'),
                                  ),
                                ],
                              ),
                            );

                            controller.dispose();

                            if (newQuantity != null && mounted) {
                              try {
                                await viewModel.updateItemQuantity(
                                  widget.listId,
                                  item.id,
                                  newQuantity,
                                );
                              } catch (error) {
                                if (mounted) {
                                  messenger.showSnackBar(
                                    SnackBar(content: Text(error.toString())),
                                  );
                                }
                              }
                            }
                          }

                          if (!routeContext.mounted) return;

                          if (option == 'delete') {
                            final confirm = await showDialog<bool>(
                              context: routeContext,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Eliminar producto'),
                                content: Text(
                                  '¿Deseas eliminar ${item.productName} de esta lista?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, false),
                                    child: const Text('Cancelar'),
                                  ),
                                  FilledButton(
                                    onPressed: () =>
                                        Navigator.pop(dialogContext, true),
                                    child: const Text('Eliminar'),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true && mounted) {
                              try {
                                await viewModel.deleteItem(
                                  widget.listId,
                                  item.id,
                                );

                                if (mounted) {
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Producto eliminado correctamente.',
                                      ),
                                    ),
                                  );
                                }
                              } catch (error) {
                                if (mounted) {
                                  messenger.showSnackBar(
                                    SnackBar(content: Text(error.toString())),
                                  );
                                }
                              }
                            }
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined),
                                SizedBox(width: 10),
                                Text('Editar cantidad'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline, color: Colors.red),
                                SizedBox(width: 10),
                                Text('Eliminar producto'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
