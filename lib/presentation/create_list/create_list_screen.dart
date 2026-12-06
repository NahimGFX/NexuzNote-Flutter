import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'create_list_view_model.dart';

class CreateListScreen extends StatefulWidget {
  const CreateListScreen({super.key});

  @override
  State<CreateListScreen> createState() => _CreateListScreenState();
}

class _CreateListScreenState extends State<CreateListScreen> {
  static const _icons = {
    '🛒': 'Compras',
    '🍎': 'Frutas',
    '🧸': 'Hogar',
    '🧺': 'Limpieza',
    '🏠': 'Casa',
    '🎓': 'Universidad',
    '💼': 'Trabajo',
    '🌈': 'Otros',
  };

  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final viewModel = context.read<CreateListViewModel>();
    final saved = await viewModel.save(_nameController.text);

    if (!mounted || !saved) return;

    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CreateListViewModel>();
    final theme = Theme.of(context);
    final saveError = viewModel.saveError;

    return PopScope(
      canPop: !viewModel.isSaving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Crear lista')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextField(
                    controller: _nameController,
                    enabled: !viewModel.isSaving,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Nombre de la lista',
                      hintText: 'Ej. Compras del sábado',
                      errorText: viewModel.nameError,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Icono de la lista', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in _icons.entries)
                        ChoiceChip(
                          label: Text('${option.key} ${option.value}'),
                          selected: viewModel.selectedIcon == option.key,
                          showCheckmark: true,
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          onSelected: viewModel.isSaving
                              ? null
                              : (_) => viewModel.selectIcon(option.key),
                        ),
                    ],
                  ),
                  if (saveError != null) ...[
                    const SizedBox(height: 20),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        saveError,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: viewModel.isSaving ? null : _save,
                    child: Text(
                      viewModel.isSaving
                          ? 'Guardando…'
                          : saveError != null
                          ? 'Reintentar'
                          : 'Guardar lista',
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
