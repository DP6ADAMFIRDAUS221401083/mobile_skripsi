import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

/// Provider untuk menangani autentikasi
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _currentUser;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _authService.currentUser != null;

  /// Listen ke auth state changes
  Stream<bool> get authStateStream {
    return _authService.authStateChanges.map((user) {
      if (user != null) {
        // Load user data dari Firestore
        _loadUserData(user.uid);
        return true;
      } else {
        _currentUser = null;
        notifyListeners();
        return false;
      }
    });
  }

  /// Login user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final result = await _authService.login(
        email: email,
        password: password,
      );

      if (result && _authService.currentUser != null) {
        await _loadUserData(_authService.currentUser!.uid);
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Register user
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final result = await _authService.register(
        email: email,
        password: password,
        displayName: displayName,
      );

      if (result && _authService.currentUser != null) {
        await _loadUserData(_authService.currentUser!.uid);
      }

      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _authService.logout();

      _currentUser = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Reset password
  Future<bool> resetPassword(String email) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _authService.resetPassword(email);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Load user data dari Firestore
  Future<void> _loadUserData(String uid) async {
    try {
      final userData = await _authService.getUserData(uid);
      _currentUser = userData;
      notifyListeners();
    } catch (e) {
      print('❌ Load user data error: $e');
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
