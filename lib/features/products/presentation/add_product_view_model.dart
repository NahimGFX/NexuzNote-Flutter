import 'package:flutter/foundation.dart';

import '../../../data/catalog_error.dart';
import '../../../domain/repositories/nexus_repository_contract.dart';

class AddProductViewModel extends ChangeNotifier {
  AddProductViewModel(this._repository);

  final NexusRepositoryContract _repository;

  bool isSaving = false;
  String? error;

  Future<bool> save({
    required String listId,
    required String name,
    required String category,
    required int quantity,
    required String emoji,
  }) async {
    if (isSaving) return false;

    isSaving = true;
    error = null;
    notifyListeners();

    try {
      await _repository.createProductAndAddToList(
        listId: listId,
        name: name.trim(),
        category: category,
        quantity: quantity,
        emoji: emoji,
      );
      return true;
    } catch (exception) {
      error = CatalogError.message(exception);
      return false;
    } finally {
      isSaving = false;
      if (hasListeners) notifyListeners();
    }
  }
}
