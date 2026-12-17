import 'json_helpers.dart';

/// The signed-in student. Stored in the Firestore collection `users`
/// with the Firebase Auth uid as the document id.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone = '',
    this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;
  final DateTime? createdAt;

  factory AppUser.fromMap(Map<String, dynamic>? map, String uid) {
    final data = map ?? const <String, dynamic>{};
    final email = readString(data['email']);
    return AppUser(
      uid: uid,
      name: readString(data['name'], email.split('@').first),
      email: email,
      phone: readString(data['phone']),
      createdAt: readDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }
}
