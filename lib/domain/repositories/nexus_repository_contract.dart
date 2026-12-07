import '../models.dart';

/// Domain contract for authentication and remote shopping data operations.
/// The presentation layer depends on this abstraction, never on Dio.
abstract interface class NexusRepositoryContract {
  Future<void> signIn(String email, String password);
  Future<void> signUp(String email, String password);
  Future<void> signOut();
  Future<bool> hasSession();
  Future<List<Product>> products();
  Future<List<ShoppingList>> lists();
  Future<List<ListItem>> items(String listId);
  Future<void> createList(String name, {String icon = '🛒'});
  Future<void> updateList(String id, String name);
  Future<void> deleteList(String id);
  Future<void> addItem(String listId, String productId, int quantity);
  Future<void> markPurchased(String id, bool value);
  Future<void> updateItemQuantity(String id, int quantity);
  Future<void> deleteItem(String id);
  Future<void> createProductAndAddToList({
    required String listId,
    required String name,
    required String category,
    required int quantity,
    required String emoji,
  });
}
