import 'package:flutter/foundation.dart';
import '../../domain/services/auth_service.dart';
import '../../data/models/auth_model.dart';

enum AuthState { initial, loading, success, error }

class AuthPresenter extends ChangeNotifier {
  final AuthService _authService;

  AuthPresenter(this._authService);

  AuthState _state = AuthState.initial;
  String? _errorMessage;
  AuthResponse? _authResponse;

  AuthState get state => _state;
  String? get errorMessage => _errorMessage;
  AuthResponse? get authResponse => _authResponse;

  Future<void> login(String username, String password) async {
    _setState(AuthState.loading);

    try {
      final response = await _authService.login(username, password);
      _authResponse = response;
      _setState(AuthState.success);
    } catch (e) {
      _errorMessage = e.toString();
      _setState(AuthState.error);
    }
  }

  Future<void> logout() async {
    _setState(AuthState.loading);

    try {
      await _authService.logout();
      _authResponse = null;
      _setState(AuthState.initial);
    } catch (e) {
      _errorMessage = e.toString();
      _setState(AuthState.error);
    }
  }

  Future<bool> checkLoginStatus() async {
    try {
      return await _authService.isLoggedIn();
    } catch (e) {
      return false;
    }
  }

  bool validateInput(String username, String password) {
    if (username.isEmpty) {
      _errorMessage = 'authentication.validation.username_required';
      return false;
    }

    if (password.isEmpty) {
      _errorMessage = 'authentication.validation.password_required';
      return false;
    }

    if (username.length < 3) {
      _errorMessage = 'Username must be at least 3 characters';
      return false;
    }

    if (password.length < 6) {
      _errorMessage = 'Password must be at least 6 characters';
      return false;
    }

    return true;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
