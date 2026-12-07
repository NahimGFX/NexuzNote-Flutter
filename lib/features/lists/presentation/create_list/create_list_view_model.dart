import 'package:flutter/foundation.dart';

import 'package:nexusnote/domain/repositories/nexus_repository_contract.dart';

class CreateListViewModel extends ChangeNotifier {
  CreateListViewModel(this._repository);

  final NexusRepositoryContract _repository;

  String selectedIcon = '🛒';
  bool isSaving = false;
  String? nameError;
  String? saveError;

  void selectIcon(String icon) {
    if (isSaving || selectedIcon == icon) return;

    selectedIcon = icon;
    notifyListeners();
  }

  Future<bool> save(String input) async {
    if (isSaving) return false;

    final name = input.trim();
    nameError = null;
    saveError = null;

    if (name.isEmpty) {
      nameError = 'Escribe un nombre para tu lista.';
    } else if (name.runes.length > 80) {
      nameError = 'Usa un máximo de 80 caracteres.';
    }

    if (nameError != null) {
      notifyListeners();
      return false;
    }

    isSaving = true;
    notifyListeners();

    try {
      await _repository.createList(name, icon: selectedIcon);
      return true;
    } catch (_) {
      saveError = 'No se pudo confirmar el guardado. Revisa tu conexión e inténtalo de nuevo.';
      return false;
    } finally {
      isSaving = false;
      if (hasListeners) notifyListeners();
    }
  }
}
