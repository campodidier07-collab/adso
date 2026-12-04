import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<bool> login(String email, String password) async {
    final user = await DBHelper.instance.login(email, password);
    if (user != null) {
      _currentUser = user;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final newUser = User(
        name: name,
        email: email,
        password: password,
        role: 'client',
      );
      final id = await DBHelper.instance.registerUser(newUser);
      if (id > 0) {
        _currentUser = User(
          id: id,
          name: name,
          email: email,
          password: password,
          role: 'client',
        );
        notifyListeners();
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
