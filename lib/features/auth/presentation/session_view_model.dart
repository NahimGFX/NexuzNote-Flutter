import 'package:flutter/foundation.dart';

import '../../../domain/repositories/nexus_repository_contract.dart';

class SessionViewModel extends ChangeNotifier {
  SessionViewModel(this.repository);
  final NexusRepositoryContract repository;
  bool busy = false, authenticated = false;
  String? error;
  Future<void> restore() async {
    authenticated = await repository.hasSession();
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
      authenticated = await repository.hasSession();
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
