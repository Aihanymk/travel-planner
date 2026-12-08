import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._repo, this._store, {String? token}) : _token = token;

  final AuthRepository _repo;
  final SecureStore _store;
  String? _token;

  bool get signedIn => _token != null;

  /// Throws ApiException; the login screen shows it.
  Future<void> login(String username, String password) async {
    final token = await _repo.login(username.trim(), password);
    await _store.saveToken(token);
    _token = token;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }
}
