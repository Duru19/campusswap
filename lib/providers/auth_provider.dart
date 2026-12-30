import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/email_code_service.dart';

/// Shared state for the signed-in user.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service, this._codes) {
    _sub = _service.userChanges().listen(_onUserChanged);
  }

  final AuthService _service;
  final EmailCodeService _codes;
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

  /// Sends a 6-digit code to [email]. Returns an error message or null.
  Future<String?> sendSignUpCode(String email) async {
    _setBusy(true);
    try {
      await _codes.sendCode(email);
      return null;
    } on EmailCodeFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not send the code. Please try again.';
    } finally {
      _setBusy(false);
    }
  }

  bool checkSignUpCode(String email, String code) =>
      _codes.verify(email, code);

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
      _codes.clear();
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

  /// Saves a new name and phone. Returns false if saved offline.
  Future<bool> updateProfile({
    required String name,
    required String phone,
  }) async {
    final current = _user;
    if (current == null) return false;
    final updated = AppUser(
      uid: current.uid,
      name: name,
      email: current.email,
      phone: phone,
      createdAt: current.createdAt,
    );
    final synced = await _service.updateProfile(updated);
    _user = updated;
    notifyListeners();
    return synced;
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
