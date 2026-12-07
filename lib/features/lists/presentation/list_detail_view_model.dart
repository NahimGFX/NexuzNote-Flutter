import 'package:flutter/foundation.dart';

import '../../../domain/repositories/nexus_repository_contract.dart';
import '../../../domain/models.dart';

class ListDetailViewModel extends ChangeNotifier {
  ListDetailViewModel(this.repository);

  final NexusRepositoryContract repository;

  List<ListItem> items = [];
  bool loading = false;
  String? error;

  Future<void> load(String listId) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      items = await repository.items(listId);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(String listId, String productId, int quantity) async {
    await repository.addItem(listId, productId, quantity);
    await load(listId);
  }

  Future<void> markPurchased(
    String listId,
    String itemId,
    bool purchased,
  ) async {
    await repository.markPurchased(itemId, purchased);
    await load(listId);
  }

  Future<void> updateItemQuantity(
    String listId,
    String itemId,
    int quantity,
  ) async {
    await repository.updateItemQuantity(itemId, quantity);
    await load(listId);
  }

  Future<void> deleteItem(String listId, String itemId) async {
    await repository.deleteItem(itemId);
    await load(listId);
  }
}
