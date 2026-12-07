import 'api_service.dart';
import '../domain/models.dart';
import '../domain/repositories/nexus_repository_contract.dart';

/// Repository boundary keeps screens and ViewModels independent from HTTP.
class NexusRepository implements NexusRepositoryContract {
  NexusRepository(this.api);
  final ApiService api;
  @override
  Future<void> signIn(String email, String password) async {
    await api.authenticate('token?grant_type=password', email, password);
  }

  @override
  Future<void> signUp(String email, String password) async {
    await api.authenticate('signup', email, password);
  }

  @override
  Future<void> signOut() => api.signOut();
  @override
  Future<bool> hasSession() => api.hasSession();
  @override
  Future<List<Product>> products() async => (await api.select(
    'products',
    query: 'select=id,name,emoji&order=name',
  )).map((e) => Product.fromJson(Map<String, dynamic>.from(e))).toList();
  @override
  Future<List<ShoppingList>> lists() async => (await api.select(
    'shopping_lists',
    query: 'select=id,name,icon&order=created_at.desc',
  )).map((e) => ShoppingList.fromJson(Map<String, dynamic>.from(e))).toList();
  @override
  Future<List<ListItem>> items(String listId) async => (await api.select(
    'shopping_list_items',
    query:
        'select=id,list_id,product_id,quantity,is_purchased,products(name)&list_id=eq.$listId&order=id.desc',
  )).map((e) => ListItem.fromJson(Map<String, dynamic>.from(e))).toList();

  @override
  Future<void> createList(String name, {String icon = '🛒'}) {
    return api.insert('shopping_lists', {'name': name, 'icon': icon});
  }

  @override
  Future<void> updateList(String id, String name) =>
      api.patch('shopping_lists', id, {'name': name});

  @override
  Future<void> deleteList(String id) => api.delete('shopping_lists', id);

  @override
  Future<void> addItem(String listId, String productId, int quantity) =>
      api.insert('shopping_list_items', {
        'list_id': listId,
        'product_id': productId,
        'quantity': quantity,
        'is_purchased': false,
      });
  @override
  Future<void> markPurchased(String id, bool value) =>
      api.patch('shopping_list_items', id, {'is_purchased': value});

  // Actualizar la cantidad de un producto.
  @override
  Future<void> updateItemQuantity(String id, int quantity) =>
      api.patch('shopping_list_items', id, {'quantity': quantity});

  // Eliminar un producto de una lista.
  @override
  Future<void> deleteItem(String id) => api.delete('shopping_list_items', id);

  // Crear producto si aún no existe y registrarlo en la lista como transacción.
  @override
  Future<void> createProductAndAddToList({
    required String listId,
    required String name,
    required String category,
    required int quantity,
    required String emoji,
  }) async {
    final existingProducts = await api.select(
      'products',
      query: 'select=id&name=eq.${Uri.encodeQueryComponent(name)}',
    );

    final String productId;
    if (existingProducts.isNotEmpty) {
      productId = '${existingProducts.first['id']}';
    } else {
      final createdProduct = await api.insertReturning('products', {
        'name': name,
        'category': category,
        'emoji': emoji,
      });
      productId = '${createdProduct['id']}';
    }

    final existingItems = await api.select(
      'shopping_list_items',
      query: 'select=id,quantity&list_id=eq.$listId&product_id=eq.$productId',
    );

    if (existingItems.isNotEmpty) {
      final item = existingItems.first;
      final itemId = '${item['id']}';
      final oldQuantity = (item['quantity'] as num).toInt();
      await api.patch('shopping_list_items', itemId, {
        'quantity': oldQuantity + quantity,
      });
    } else {
      await api.insert('shopping_list_items', {
        'list_id': listId,
        'product_id': productId,
        'quantity': quantity,
        'is_purchased': false,
      });
    }
  }
}
