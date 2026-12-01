import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:do_math/model/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService;

  AuthController({required this._authService});

  bool _isLoading = false;
  bool _isCreatingAccount = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isCreatingAccount => _isCreatingAccount;
  String? get errorMessage => _errorMessage;

  Stream<User?> get authStateChanges => _authService.authStateChanges;
  User? get currentUser => _authService.currentUser;

  Future<bool> signIn({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signIn(email: email, password: password);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp({required String username, required String email, required String password}) async {
    _isLoading = true;
    _isCreatingAccount = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signUp(
        username: username,
        email: email,
        password: password,
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      _isCreatingAccount = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _errorMessage = null;
    await _authService.signOut();
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}