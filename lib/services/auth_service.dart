import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/pocketbase_service.dart';

class AuthProvider with ChangeNotifier {
  final PocketBaseService _pocketbaseService = PocketBaseService();

  Usuario? _user;
  bool _isLoading = false;
  String? _error;

  Usuario? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  // Inicializar (verificar si hay sesión guardada)
  Future<void> initialize() async {
    _setLoading(true);
    await _pocketbaseService.initialize();
    _user = _pocketbaseService.currentUser;
    _setLoading(false);
  }

  // Login
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    final result = await _pocketbaseService.login(email, password);

    if (result['success']) {
      _user = result['user'];
      _setLoading(false);
      return true;
    } else {
      _setError(result['error']);
      _setLoading(false);
      return false;
    }
  }

  // Registro
  Future<bool> register(String email, String password, String name) async {
    _setLoading(true);
    _clearError();

    final result = await _pocketbaseService.register(email, password, name);

    if (result['success']) {
      _user = result['user'];
      _setLoading(false);
      return true;
    } else {
      _setError(result['error']);
      _setLoading(false);
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    await _pocketbaseService.logout();
    _user = null;
    _clearError();
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}