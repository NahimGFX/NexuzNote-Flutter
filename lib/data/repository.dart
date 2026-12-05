import 'api_service.dart';
import '../domain/models.dart';

/// Repository boundary keeps screens and ViewModels independent from HTTP.
class NexusRepository {
  NexusRepository(this.api);
  final ApiService api;
  Future<void> signIn(String email, String password) async {
    await api.authenticate('token?grant_type=password', email, password);
  }

  Future<void> signUp(String email, String password) async {
    await api.authenticate('signup', email, password);
  }

  Future<void> signOut() => api.signOut();
  Future<List<Product>> products() async => (await api.select(
    'products',
    query: 'select=id,name,emoji&order=name',
  )).map((e) => Product.fromJson(Map<String, dynamic>.from(e))).toList();
  Future<List<ShoppingList>> lists() async => (await api.select(
    'shopping_lists',
    query: 'select=id,name,icon&order=created_at.desc',
  )).map((e) => ShoppingList.fromJson(Map<String, dynamic>.from(e))).toList();
  Future<List<ListItem>> items(String listId) async => (await api.select(
    'shopping_list_items',
    query:
        'select=id,list_id,product_id,quantity,is_purchased,products(name)&list_id=eq.$listId&order=id.desc',
  )).map((e) => ListItem.fromJson(Map<String, dynamic>.from(e))).toList();
  Future<void> createList(String name) =>
      api.insert('shopping_lists', {'name': name});
  Future<void> addItem(String listId, String productId, int quantity) =>
      api.insert('shopping_list_items', {
        'list_id': listId,
        'product_id': productId,
        'quantity': quantity,
        'is_purchased': false,
      });
  Future<void> markPurchased(String id, bool value) =>
      api.patch('shopping_list_items', id, {'is_purchased': value});
}
