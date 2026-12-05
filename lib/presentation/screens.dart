import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../data/repository.dart';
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
  final email = TextEditingController(), password = TextEditingController();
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
                      validator: (v) => v != null && v.contains('@')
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
                      validator: (v) => v != null && v.length >= 6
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
                                  if (ok && context.mounted) context.go('/');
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<CatalogViewModel>().load(),
    );
  }

  Future<void> _newList() async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nueva lista'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nombre'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty && mounted) {
      try {
        await context.read<CatalogViewModel>().createList(name);
      } catch (e) {
        if (mounted) _showError('$e');
      }
    }
  }

  void _showError(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CatalogViewModel>();
    final wide = MediaQuery.sizeOf(context).width > 700;
    return Scaffold(
      appBar: AppBar(
        title: const Text('NexusNote'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await context.read<SessionViewModel>().signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newList,
        icon: const Icon(Icons.add),
        label: const Text('Nueva lista'),
      ),
      body: RefreshIndicator(
        onRefresh: vm.load,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Organiza tus compras',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('Consulta tus productos y listas desde la nube.'),
            const SizedBox(height: 24),
            if (vm.loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
            if (vm.error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 36),
                      const SizedBox(height: 8),
                      Text(
                        'No se pudieron cargar los datos: ${vm.error}',
                        textAlign: TextAlign.center,
                      ),
                      TextButton.icon(
                        onPressed: vm.load,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
            if (!vm.loading && vm.error == null) ...[
              Text(
                'Mis listas (${vm.lists.length})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (vm.lists.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Aún no hay listas. Crea una para comenzar.'),
                  ),
                ),
              if (wide)
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: vm.lists
                      .map((l) => SizedBox(width: 320, child: _listCard(l)))
                      .toList(),
                )
              else
                ...vm.lists.map(_listCard),
              const SizedBox(height: 28),
              Text('Productos', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (vm.products.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No hay productos en el catálogo remoto.'),
                  ),
                ),
              if (wide)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: vm.products.map(_productCard).toList(),
                )
              else
                ...vm.products.map(_productCard),
            ],
          ],
        ),
      ),
    );
  }

  Widget _listCard(ShoppingList l) => Card(
    child: ListTile(
      leading: CircleAvatar(child: Text(l.icon)),
      title: Text(l.name),
      subtitle: const Text('Lista de compras'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/lists/${l.id}', extra: l.name),
    ),
  );
  Widget _productCard(Product p) => Card(
    child: ListTile(
      leading: Text(p.emoji, style: const TextStyle(fontSize: 24)),
      title: Text(p.name),
      subtitle: const Text('Producto del catálogo'),
    ),
  );
}

class ListDetailScreen extends StatefulWidget {
  const ListDetailScreen({
    super.key,
    required this.listId,
    required this.listName,
  });
  final String listId, listName;
  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends State<ListDetailScreen> {
  bool loading = true;
  String? error;
  List<ListItem> items = [];
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      items = await context.read<NexusRepository>().items(widget.listId);
    } catch (e) {
      error = '$e';
    } finally {
      if (mounted) setState(() => loading = false);
    }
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
    final qty = TextEditingController(text: '1');
    final result = await showDialog<(Product, int)>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: const Text('Agregar producto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Product>(
                initialValue: selected,
                items: catalog.products
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) refresh(() => selected = v);
                },
                decoration: const InputDecoration(labelText: 'Producto'),
              ),
              TextField(
                controller: qty,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Cantidad'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final n = int.tryParse(qty.text);
                if (n != null && n > 0) Navigator.pop(ctx, (selected, n));
              },
              child: const Text('Agregar'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (result != null) {
      final repository = context.read<NexusRepository>();
      final messenger = ScaffoldMessenger.of(context);
      try {
        await repository.addItem(widget.listId, result.$1.id, result.$2);
        await _load();
      } catch (e) {
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.listName)),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _add,
      icon: const Icon(Icons.add),
      label: const Text('Agregar'),
    ),
    body: RefreshIndicator(
      onRefresh: _load,
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_off),
                      Text('Error: $error'),
                      TextButton(
                        onPressed: _load,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : items.isEmpty
          ? ListView(
              children: [
                SizedBox(
                  height: 240,
                  child: Center(
                    child: Text('Esta lista aún no tiene productos.'),
                  ),
                ),
              ],
            )
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final item = items[i];
                return CheckboxListTile(
                  value: item.purchased,
                  title: Text(item.productName),
                  subtitle: Text('Cantidad: ${item.quantity}'),
                  onChanged: (value) async {
                    final repository = context.read<NexusRepository>();
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await repository.markPurchased(item.id, value ?? false);
                      await _load();
                    } catch (e) {
                      if (mounted) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(e.toString())),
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
