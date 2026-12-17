import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// Shared state for the signed-in user.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) {
    _sub = _service.userChanges().listen(_onUserChanged);
  }

  final AuthService _service;
  StreamSubscription<AppUser?>? _sub;

  AppUser? _user;
  bool _initializing = true;
  bool _busy = false;
  bool _signingUp = false;

  AppUser? get user => _user;
  bool get isSignedIn => _user != null;

  /// True until Firebase tells us whether a session already exists.
  bool get isInitializing => _initializing;

  /// True while a login / sign-up request is running.
  bool get isBusy => _busy;

  void _onUserChanged(AppUser? user) {
    // During sign-up the profile is set by signUp() itself.
    if (_signingUp && user != null) return;
    _user = user;
    _initializing = false;
    notifyListeners();
  }

  /// Returns null on success, otherwise an error message.
  Future<String?> signIn(String email, String password) async {
    _setBusy(true);
    try {
      _user = await _service.signIn(email, password);
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Login failed. Please try again.';
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    _signingUp = true;
    _setBusy(true);
    try {
      _user = await _service.signUp(
        name: name,
        email: email,
        password: password,
        phone: phone,
      );
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Sign up failed. Please try again.';
    } finally {
      _signingUp = false;
      _setBusy(false);
    }
  }

  Future<void> signOut() async {
    await _service.signOut();
    _user = null;
    notifyListeners();
  }

  void _setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
