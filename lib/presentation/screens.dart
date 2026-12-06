import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../domain/catalog/list_filter.dart';
import '../domain/catalog/product_filter.dart';

import '../domain/models.dart';
import 'view_models.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.createAccount});

  final bool createAccount;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SessionViewModel>();

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            padding: const EdgeInsets.all(28),
            shrinkWrap: true,
            children: [
              const Icon(
                Icons.shopping_basket_outlined,
                size: 58,
                color: Color(0xff39745a),
              ),
              const SizedBox(height: 20),
              Text(
                'NexusNote',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                widget.createAccount
                    ? 'Crea tu cuenta para organizar compras'
                    : 'Tus compras, organizadas en un solo lugar',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Form(
                key: form,
                child: Column(
                  children: [
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) => value != null && value.contains('@')
                          ? null
                          : 'Ingresa un correo válido',
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (value) => value != null && value.length >= 6
                          ? null
                          : 'Usa al menos 6 caracteres',
                    ),
                    if (vm.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          vm.error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: vm.busy
                            ? null
                            : () async {
                                if (form.currentState!.validate()) {
                                  final ok = await context
                                      .read<SessionViewModel>()
                                      .authenticate(
                                        email.text.trim(),
                                        password.text,
                                        create: widget.createAccount,
                                      );

                                  if (ok && context.mounted) {
                                    context.go('/');
                                  }
                                }
                              },
                        child: vm.busy
                            ? const CircularProgressIndicator()
                            : Text(
                                widget.createAccount
                                    ? 'Crear cuenta'
                                    : 'Iniciar sesión',
                              ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go(
                        widget.createAccount ? '/login' : '/signup',
                      ),
                      child: Text(
                        widget.createAccount
                            ? 'Ya tengo una cuenta'
                            : 'Crear cuenta',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  final TextEditingController _listSearchController = TextEditingController();

  String _searchQuery = '';
  String _listSearchQuery = '';

  ProductOrder _productOrder = ProductOrder.ascending;

  bool _creatingList = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CatalogViewModel>().load();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _listSearchController.dispose();
    super.dispose();
  }

  Future<void> _newList() async {
    if (_creatingList) return;

    final formKey = GlobalKey<FormState>();
    String listName = '';

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.shopping_cart_outlined),
          title: const Text('Nueva lista de compras'),
          content: Form(
            key: formKey,
            child: TextFormField(
              autofocus: true,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre de la lista',
                hintText: 'Ej. Compras de la semana',
                prefixIcon: Icon(Icons.edit_outlined),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                listName = value.trim();
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa un nombre para la lista';
                }

                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, listName);
                }
              },
              child: const Text('Crear lista'),
            ),
          ],
        );
      },
    );

    if (!mounted || name == null || name.isEmpty) {
      return;
    }

    setState(() {
      _creatingList = true;
    });

    final vm = context.read<CatalogViewModel>();

    try {
      await vm.createList(name);

      if (!mounted) return;

      if (vm.error != null) {
        _showMessage('Lista creada. No se pudo actualizar el catálogo.');
      } else {
        _showMessage('Lista creada correctamente.');
      }
    } catch (error) {
      if (mounted) {
        _showMessage('No se pudo crear la lista: $error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _creatingList = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signOut() async {
    try {
      await context.read<SessionViewModel>().signOut();

      if (mounted) {
        context.go('/login');
      }
    } catch (error) {
      if (mounted) {
        _showMessage('No se pudo cerrar sesión.');
      }
    }
  }

  Future<void> _refreshCatalog() async {
    final vm = context.read<CatalogViewModel>();

    if (vm.loading || vm.saving || _creatingList) return;

    await vm.load();

    if (!mounted) return;

    if (vm.error == null) {
      _showMessage('Datos actualizados correctamente.');
    }
  }

  Widget _welcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF205D45), Color(0xFF39745A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TU ORGANIZADOR DE COMPRAS',
                  style: TextStyle(
                    color: Color(0xFFC7EDDB),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '¡Bienvenido a NexusNote!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Planifica tus compras y organiza tus listas '
                  'en un solo lugar.',
                  style: TextStyle(color: Color(0xFFE1F4E8), height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const ExcludeSemantics(
  child: Icon(
    Icons.shopping_cart_outlined,
    color: Colors.white,
    size: 38,
  ),
)
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required String title,
    required int total,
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
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: colors.onPrimaryContainer, size: 26),
            ),
            const SizedBox(height: 12),
            Text(
              '$total',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, int total) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Chip(label: Text('$total'), visualDensity: VisualDensity.compact),
      ],
    );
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
        trailing: Icon(Icons.chevron_right, color: colors.primary),
        onTap: () async {
          await context.push('/lists/${list.id}', extra: list.name);
          if (!mounted) return;
          await context.read<CatalogViewModel>().load();
        },
      ),
    );
  }

  
Widget _productCard(Product product) {
  final colors = Theme.of(context).colorScheme;

  return Semantics(
    container: true,
    label: 'Producto del catálogo: ${product.name}',
    excludeSemantics: true,
    child: Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(
                  alpha: 0.55,
                ),
                shape: BoxShape.circle,
              ),
              child: Text(
                product.emoji,
                style: const TextStyle(fontSize: 30),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              product.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Producto del catálogo',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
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

  Widget _listSearchField(int totalResults, int totalLists) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _listSearchController,
          onChanged: (value) {
            setState(() {
              _listSearchQuery = value;
            });
          },
          decoration: InputDecoration(
            labelText: 'Buscar mis listas',
            hintText: 'Ej. Compras de la semana',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _listSearchQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Limpiar búsqueda de listas',
                    onPressed: () {
                      _listSearchController.clear();
                      setState(() {
                        _listSearchQuery = '';
                      });
                    },
                    icon: const Icon(Icons.close),
                  )
                : null,
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '$totalResults de $totalLists listas',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _searchField(int totalResults, int totalProducts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            labelText: 'Buscar productos',
            hintText: 'Ej. Arroz, leche, pan...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Limpiar búsqueda',
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                    icon: const Icon(Icons.close),
                  )
                : null,
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<ProductOrder>(
          initialValue: _productOrder,
          decoration: InputDecoration(
            labelText: 'Ordenar productos',
            prefixIcon: const Icon(Icons.filter_list),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
          items: const [
            DropdownMenuItem(
              value: ProductOrder.ascending,
              child: Text('Ascendente (A-Z)'),
            ),
            DropdownMenuItem(
              value: ProductOrder.descending,
              child: Text('Descendente (Z-A)'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _productOrder = value;
              });
            }
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '$totalResults de $totalProducts productos',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            TextButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _productOrder = ProductOrder.ascending;
                });
              },
              icon: const Icon(Icons.restart_alt),
              label: const Text('Restablecer'),
            ),
          ],
        ),
      ],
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
    final filteredProducts = ProductFilter.apply(
      products: vm.products,
      query: _searchQuery,
      order: _productOrder,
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
            tooltip: 'Actualizar datos',
            onPressed: vm.loading || vm.saving || _creatingList
                ? null
                : _refreshCatalog,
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
          onRefresh: () async {
            if (!vm.loading && !_creatingList) {
              await vm.load();
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;

                      final listColumns = width >= 750
                          ? 3
                          : width >= 500
                          ? 2
                          : 1;

                      final productColumns = width >= 900
                          ? 4
                          : width >= 600
                          ? 3
                          : width >= 340
                          ? 2
                          : 1;

                      final listWidth =
                          (width - (listColumns - 1) * 12) / listColumns;

                      final productWidth =
                          (width - (productColumns - 1) * 12) / productColumns;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _welcomeCard(),
                          const SizedBox(height: 24),

                          // Estado de carga.
                          if (vm.loading)
                            const Padding(
                              padding: EdgeInsets.all(40),
                              child: Column(
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(height: 16),
                                  Text('Cargando tus compras...'),
                                ],
                              ),
                            )
                          // Estado de error.
                          else if (vm.error != null)
                            _emptyState(
                              icon: Icons.cloud_off_outlined,
                              title: 'No se pudieron cargar los datos',
                              message: vm.error!,
                              actionLabel: 'Reintentar',
                              onAction: vm.load,
                            )
                          // Estado con datos.
                          else ...[
                                                  
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final cards = [
                              _summaryCard(
                                icon: Icons.list_alt_outlined,
                                title: 'Mis listas',
                                total: vm.lists.length,
                              ),
                              _summaryCard(
                                icon: Icons.inventory_2_outlined,
                                title: 'Productos',
                                total: vm.products.length,
                              ),
                            ];

                            if (constraints.maxWidth < 320) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  cards[0],
                                  const SizedBox(height: 12),
                                  cards[1],
                                ],
                              );
                            }

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: cards[0]),
                                const SizedBox(width: 12),
                                Expanded(child: cards[1]),
                              ],
                            );
                          },
                        ),

                           const SizedBox(height: 36),

                          _sectionTitle(
                            'Mis listas de compras',
                            vm.lists.length,
                          ),
                          const SizedBox(height: 20),

                          if (vm.lists.isNotEmpty) ...[
                            _listSearchField(
                              filteredLists.length,
                              vm.lists.length,
                            ),
                            const SizedBox(height: 20),
                          ],

                            if (vm.lists.isEmpty)
                              _emptyState(
                                icon: Icons.shopping_cart_outlined,
                                title: 'Todavía no tienes listas',
                                message:
                                    'Presiona Nueva lista para comenzar '
                                    'a organizar tus compras.',
                              )
                            else if (filteredLists.isEmpty)
                              _emptyState(
                                icon: Icons.search_off,
                                title: 'No se encontraron listas',
                                message: 'Intenta buscar con otro nombre.',
                                actionLabel: 'Limpiar búsqueda',
                                onAction: () {
                                  _listSearchController.clear();
                                  setState(() {
                                    _listSearchQuery = '';
                                  });
                                },
                              )
                            else
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: filteredLists.map((list) {
                                  return SizedBox(
                                    width: listWidth,
                                    child: _listCard(list),
                                  );
                                }).toList(),
                              ),

                            const SizedBox(height: 28),

                            _sectionTitle(
                              'Catálogo de productos',
                              vm.products.length,
                            ),
                            const SizedBox(height: 14),

                            _searchField(
                              filteredProducts.length,
                              vm.products.length,
                            ),

                            if (vm.products.isEmpty)
                              _emptyState(
                                icon: Icons.inventory_2_outlined,
                                title: 'Catálogo vacío',
                                message:
                                    'No hay productos disponibles '
                                    'en el catálogo remoto.',
                                actionLabel: 'Actualizar',
                                onAction: _creatingList ? null : vm.load,
                              )
                            else if (filteredProducts.isEmpty)
                              _emptyState(
                                icon: Icons.search_off,
                                title: 'Sin resultados',
                                message:
                                    'No encontramos productos '
                                    'con esa búsqueda.',
                                actionLabel: 'Limpiar búsqueda',
                                onAction: () {
                                  _searchController.clear();

                                  setState(() {
                                    _searchQuery = '';
                                  });
                                },
                              )
                            else
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: filteredProducts.map((product) {
                                  return SizedBox(
                                    width: productWidth,
                                    child: _productCard(product),
                                  );
                                }).toList(),
                              ),

                            const SizedBox(height: 28),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.cloud_done_outlined,
                                  color: colors.primary,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                const Flexible(
                                  child: Text(
                                    'Datos consultados desde Supabase',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      );
                    },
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

  Future<void> _add() async {
    final catalog = context.read<CatalogViewModel>();

    if (catalog.products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay productos remotos para agregar.')),
      );
      return;
    }

    Product selected = catalog.products.first;
    final quantityController = TextEditingController(text: '1');

    final result = await showDialog<(Product, int)>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: const Text('Agregar producto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Product>(
                initialValue: selected,
                items: catalog.products
                    .map(
                      (product) => DropdownMenuItem(
                        value: product,
                        child: Text(product.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    refresh(() => selected = value);
                  }
                },
                decoration: const InputDecoration(labelText: 'Producto'),
              ),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Cantidad'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final quantity = int.tryParse(quantityController.text);
                if (quantity != null && quantity > 0) {
                  Navigator.pop(dialogContext, (selected, quantity));
                }
              },
              child: const Text('Agregar'),
            ),
          ],
        ),
      ),
    );

    quantityController.dispose();

    if (!mounted || result == null) {
      return;
    }

    final viewModel = context.read<ListDetailViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    try {
      await viewModel.addItem(widget.listId, result.$1.id, result.$2);
    } catch (error) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ListDetailViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.listName)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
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

                  return CheckboxListTile(
                    value: item.purchased,
                    title: Text(item.productName),
                    subtitle: Text('Cantidad: ${item.quantity}'),
                    onChanged: (value) async {
                      final viewModel = context.read<ListDetailViewModel>();
                      final messenger = ScaffoldMessenger.of(context);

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
                  );
                },
              ),
      ),
    );
  }
}
