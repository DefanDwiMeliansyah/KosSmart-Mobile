import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../../../core/storage/token_storage.dart';

class AuthController extends ChangeNotifier {
  User? user;
  bool loading = true;

  AuthController() {
    checkAuth();
  }

  bool get isLoggedIn => user != null;

  Future<void> checkAuth() async {
    try {
      final token = await TokenStorage.get();
      if (token == null) {
        loading = false;
        notifyListeners();
        return;
      }

      user = await AuthService().me();
    } catch (_) {
      await TokenStorage.clear();
      user = null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    user = await AuthService().login(email, password);
    notifyListeners();
  }

  Future<void> logout() async {
    await TokenStorage.clear();
    user = null;
    notifyListeners();
  }
}
