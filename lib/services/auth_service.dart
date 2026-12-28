import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'firestore_write.dart';

/// Thrown with a message that can be shown directly to the user.
class AuthFailure implements Exception {
  AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// All Firebase Authentication code lives here. Widgets never call
/// FirebaseAuth directly.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? db})
      : _authOverride = auth,
        _dbOverride = db;

  // Created lazily so tests can use a fake service without Firebase.
  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _dbOverride;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _dbOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// Emits the signed-in user (or null). Firebase keeps the session on
  /// the device, so a user who reopens the app is still signed in.
  Stream<AppUser?> userChanges() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      return _loadProfile(user);
    });
  }

  Future<AppUser> _loadProfile(User user) async {
    final fallback = AppUser(
      uid: user.uid,
      name: user.displayName ?? (user.email ?? '').split('@').first,
      email: user.email ?? '',
    );
    try {
      final doc = await _users.doc(user.uid).get();
      if (!doc.exists) return fallback;
      final profile = AppUser.fromMap(doc.data(), user.uid);
      return profile.email.isEmpty ? fallback : profile;
    } catch (_) {
      // If the profile cannot be read (e.g. offline) we still let the
      // user in with the data from Firebase Auth.
      return fallback;
    }
  }

  Future<AppUser> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await _loadProfile(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e));
    }
  }

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = result.user!;
      await user.updateDisplayName(name);

      final profile = AppUser(
        uid: user.uid,
        name: name,
        email: email.trim().toLowerCase(),
        phone: phone,
        createdAt: DateTime.now(),
      );
      await _users.doc(user.uid).set(profile.toMap());
      return profile;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_message(e));
    } on FirebaseException {
      throw AuthFailure(
        'Account created, but the profile could not be saved. '
        'Please check your connection.',
      );
    }
  }

  /// Updates the name and phone in `users/{uid}` and the Auth display name.
  /// Returns false if the change was saved offline and will sync later.
  Future<bool> updateProfile(AppUser user) async {
    final current = _auth.currentUser;
    if (current != null && current.displayName != user.name) {
      // Not awaited: Firebase Auth needs a connection, Firestore does not.
      current.updateDisplayName(user.name).ignore();
    }
    return waitForServer(
      _users.doc(user.uid).set(user.toMap(), SetOptions(merge: true)),
    );
  }

  Future<void> signOut() => _auth.signOut();

  String _message(FirebaseAuthException e) {
    switch (e.code) {
      case 'wrong-password':
      case 'invalid-credential':
      case 'user-not-found':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'This email is already in use. Try logging in.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'invalid-email':
        return 'This email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
