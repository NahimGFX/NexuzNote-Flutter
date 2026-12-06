import 'package:flutter/foundation.dart';

import '../data/catalog_error.dart';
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
  bool saving = false;

  String? error;

  Future<void> load() async {
    if (loading || saving) return;

    await _fetchCatalog();
  }

  Future<void> _fetchCatalog() async {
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
      products = [];
      lists = [];
      error = CatalogError.message(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> createList(String name) async {
    if (saving || loading) {
      throw Exception('Hay una operación en proceso.');
    }

    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw Exception('Ingresa un nombre para la lista.');
    }

    if (cleanName.length > 80) {
      throw Exception('El nombre no puede superar los 80 caracteres.');
    }

    saving = true;
    notifyListeners();

    try {
      await repository.createList(cleanName);
      await _fetchCatalog();
    } catch (e) {
      throw Exception(CatalogError.message(e));
    } finally {
      saving = false;
      notifyListeners();
    }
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
  Future<void> updateItemQuantity(
    String listId,
    String itemId,
    int quantity,
  ) async {
    await repository.updateItemQuantity(itemId, quantity);
    await load(listId);
  }

  Future<void> deleteItem(
    String listId,
    String itemId,
  ) async {
    await repository.deleteItem(itemId);
    await load(listId);
  }
}
