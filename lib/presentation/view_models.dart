import 'package:flutter/foundation.dart';

import '../data/repository.dart';
import '../data/api_service.dart';
import '../domain/models.dart';

class SessionViewModel extends ChangeNotifier {
  SessionViewModel(this.repository, this.api);
  final NexusRepository repository;
  final ApiService api;
  bool busy = false, authenticated = false;
  String? error;
  Future<void> restore() async {
    authenticated = await api.hasSession();
    notifyListeners();
  }

  Future<bool> authenticate(
    String email,
    String password, {
    bool create = false,
  }) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      if (create) {
        await repository.signUp(email, password);
      } else {
        await repository.signIn(email, password);
      }
      authenticated = await api.hasSession();
      if (!authenticated) {
        error =
            'Revisa tu correo para confirmar la cuenta y luego inicia sesión.';
      }
      return authenticated;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await repository.signOut();
    authenticated = false;
    notifyListeners();
  }
}

class CatalogViewModel extends ChangeNotifier {
  CatalogViewModel(this.repository);
  final NexusRepository repository;
  List<Product> products = [];
  List<ShoppingList> lists = [];
  bool loading = false;
  String? error;
  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await Future.wait([
        repository.products(),
        repository.lists(),
      ]);
      products = result[0] as List<Product>;
      lists = result[1] as List<ShoppingList>;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> createList(String name) async {
    await repository.createList(name);
    await load();
  }
}

class ListDetailViewModel extends ChangeNotifier {
  ListDetailViewModel(this.repository);

  final NexusRepository repository;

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
}
