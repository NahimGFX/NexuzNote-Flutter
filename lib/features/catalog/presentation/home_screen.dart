import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../domain/catalog/list_filter.dart';
import '../../../domain/models.dart';
import '../../auth/presentation/session_view_model.dart';
import 'catalog_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _listSearchController = TextEditingController();
  String _listSearchQuery = '';
  bool _creatingList = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CatalogViewModel>().load();
    });
  }

  @override
  void dispose() {
    _listSearchController.dispose();
    super.dispose();
  }

  Future<void> _newList() async {
    if (_creatingList) return;
    setState(() => _creatingList = true);
    try {
      final created = await context.push<bool>('/lists/new');
      if (!mounted || created != true) return;
      final catalog = context.read<CatalogViewModel>();
      await catalog.load();
      if (!mounted) return;
      _showMessage(
        catalog.error == null
            ? 'Lista creada correctamente.'
            : 'Lista creada. No se pudieron actualizar los datos.',
      );
    } finally {
      if (mounted) setState(() => _creatingList = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signOut() async {
    try {
      await context.read<SessionViewModel>().signOut();
      if (mounted) context.go('/login');
    } catch (_) {
      if (mounted) _showMessage('No se pudo cerrar sesión.');
    }
  }

  Future<void> _openList(ShoppingList list) async {
    await context.push('/lists/${list.id}', extra: list.name);
    if (mounted) await context.read<CatalogViewModel>().load();
  }

  Future<void> _editList(ShoppingList list) async {
    final controller = TextEditingController(text: list.name);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar lista'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nombre de la lista'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !mounted) return;

    try {
      await context.read<CatalogViewModel>().updateList(list.id, name);
      if (mounted) _showMessage('Lista actualizada correctamente.');
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Future<void> _deleteList(ShoppingList list) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar lista'),
        content: Text(
          '¿Quieres eliminar "${list.name}"? También se eliminarán los elementos registrados dentro de ella.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await context.read<CatalogViewModel>().deleteList(list.id);
      if (mounted) _showMessage('Lista eliminada.');
    } catch (error) {
      if (mounted) {
        _showMessage(error.toString().replaceFirst('Exception: ', ''));
      }
    }
  }

  Widget _listCard(ShoppingList list) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: colors.primaryContainer,
          child: Text(list.icon, style: const TextStyle(fontSize: 23)),
        ),
        title: Text(
          list.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: const Text('Ver lista de compras'),
        minTileHeight: 72,
        trailing: PopupMenuButton<String>(
          tooltip: 'Opciones de lista',
          onSelected: (action) {
            if (action == 'edit') _editList(list);
            if (action == 'delete') _deleteList(list);
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Editar')),
            PopupMenuItem(value: 'delete', child: Text('Eliminar')),
          ],
        ),
        onTap: () => _openList(list),
      ),
    );
  }

  Widget _welcomeCard() {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NEXUSNOTE',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Organiza tus compras',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tus listas, en un solo lugar.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.8),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              color: colors.primary,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String message,
    VoidCallback? onAction,
    String? actionLabel,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              Icon(icon, size: 42, color: colors.primary),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              if (onAction != null && actionLabel != null) ...[
                const SizedBox(height: 16),
                FilledButton.tonal(
                  onPressed: onAction,
                  child: Text(actionLabel),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogViewModel>();
    final colors = Theme.of(context).colorScheme;
    final filteredLists = ListFilter.apply(
      lists: vm.lists,
      query: _listSearchQuery,
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.shopping_basket_outlined, color: colors.primary),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'NexusNote',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar listas',
            onPressed: vm.loading || vm.saving || _creatingList
                ? null
                : vm.load,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: _creatingList ? null : _signOut,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: vm.loading || vm.saving || vm.error != null || _creatingList
            ? null
            : _newList,
        icon: _creatingList || vm.saving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add),
        label: Text(_creatingList || vm.saving ? 'Creando...' : 'Nueva lista'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: vm.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _welcomeCard(),
                      const SizedBox(height: 24),
                      Text(
                        'Mis listas',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 18),
                      if (vm.loading)
                        const Padding(
                          padding: EdgeInsets.all(40),
                          child: Column(
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text('Cargando tus listas...'),
                            ],
                          ),
                        )
                      else if (vm.error != null)
                        _emptyState(
                          icon: Icons.cloud_off_outlined,
                          title: 'No se pudieron cargar tus listas',
                          message: vm.error!,
                          actionLabel: 'Reintentar',
                          onAction: vm.load,
                        )
                      else if (vm.lists.isEmpty)
                        _emptyState(
                          icon: Icons.shopping_cart_outlined,
                          title: 'Todavía no tienes listas',
                          message: 'Crea una lista para comenzar a organizar tus compras.',
                        )
                      else ...[
                        TextField(
                          controller: _listSearchController,
                          onChanged: (value) =>
                              setState(() => _listSearchQuery = value),
                          decoration: InputDecoration(
                            labelText: 'Buscar mis listas',
                            hintText: 'Ej. Compras de la semana',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _listSearchQuery.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Limpiar búsqueda',
                                    onPressed: () {
                                      _listSearchController.clear();
                                      setState(() => _listSearchQuery = '');
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (filteredLists.isEmpty)
                          _emptyState(
                            icon: Icons.search_off,
                            title: 'No se encontraron listas',
                            message: 'Prueba con otro nombre.',
                            actionLabel: 'Limpiar búsqueda',
                            onAction: () {
                              _listSearchController.clear();
                              setState(() => _listSearchQuery = '');
                            },
                          )
                        else
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = constraints.maxWidth >= 750
                                  ? 3
                                  : constraints.maxWidth >= 500
                                  ? 2
                                  : 1;
                              final cardWidth =
                                  (constraints.maxWidth - (columns - 1) * 12) /
                                  columns;
                              return Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: filteredLists
                                    .map(
                                      (list) => SizedBox(
                                        width: cardWidth,
                                        child: _listCard(list),
                                      ),
                                    )
                                    .toList(),
                              );
                            },
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
