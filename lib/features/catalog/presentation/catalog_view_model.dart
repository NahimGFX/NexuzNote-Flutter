import 'package:flutter/foundation.dart';

import '../../../data/catalog_error.dart';
import '../../../domain/repositories/nexus_repository_contract.dart';
import '../../../domain/models.dart';

class CatalogViewModel extends ChangeNotifier {
  CatalogViewModel(this.repository);

  final NexusRepositoryContract repository;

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

  Future<void> updateList(String id, String name) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw Exception('Ingresa un nombre para la lista.');
    if (cleanName.length > 80) {
      throw Exception('El nombre no puede superar los 80 caracteres.');
    }
    if (saving || loading) throw Exception('Hay una operación en proceso.');

    saving = true;
    notifyListeners();
    try {
      await repository.updateList(id, cleanName);
      await _fetchCatalog();
    } catch (e) {
      throw Exception(CatalogError.message(e));
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  Future<void> deleteList(String id) async {
    if (saving || loading) throw Exception('Hay una operación en proceso.');

    saving = true;
    notifyListeners();
    try {
      await repository.deleteList(id);
      await _fetchCatalog();
    } catch (e) {
      throw Exception(CatalogError.message(e));
    } finally {
      saving = false;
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
