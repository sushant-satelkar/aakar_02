import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// 🔑 Auth Provider — manages authentication state across the app
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;

  // ─── Check existing session ──────────────────────────────────────────────

  Future<void> checkSession() async {
    _setLoading(true);
    _currentUser = await _authService.getCurrentUser();
    _setLoading(false);
  }

  // ─── Login ─────────────────────────────────────────────────────────────────

  /// Returns true on success, false on failure (errorMessage is set).
  Future<bool> login({required String email, required String password}) async {
    _clearError();
    _setLoading(true);

    if (email.trim().isEmpty || password.isEmpty) {
      _errorMessage = 'Please fill in all fields';
      _setLoading(false);
      return false;
    }

    final user = await _authService.loginUser(email: email, password: password);
    _setLoading(false);

    if (user == null) {
      _errorMessage = 'Invalid email or password';
      notifyListeners();
      return false;
    }

    _currentUser = user;
    notifyListeners();
    return true;
  }

  // ─── Register ──────────────────────────────────────────────────────────────

  /// Returns true on success, false on failure (errorMessage is set).
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required String role,
  }) async {
    _clearError();

    // UI-level validation
    if (fullName.trim().isEmpty || email.trim().isEmpty || password.isEmpty || role.isEmpty) {
      _errorMessage = 'All fields are required';
      notifyListeners();
      return false;
    }

    if (password != confirmPassword) {
      _errorMessage = 'Passwords do not match';
      notifyListeners();
      return false;
    }

    _setLoading(true);

    try {
      await _authService.registerUser(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
        role: role,
      );

      // Auto-login after registration
      _currentUser = await _authService.getCurrentUser();
      _setLoading(false);
      return true;
    } catch (e) {
      // Catch specific exceptions from AuthService
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // ─── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await _authService.clearSession();
    _currentUser = null;
    notifyListeners();
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
