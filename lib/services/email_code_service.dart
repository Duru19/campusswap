import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

/// Thrown with a message that can be shown directly to the user.
class EmailCodeFailure implements Exception {
  EmailCodeFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Sends a 6-digit sign-up code by email using the EmailJS REST API.
class EmailCodeService {
  EmailCodeService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // EmailJS settings (Dashboard → Email Services / Email Templates /
  // Account → Public Key). The public key is meant to be public.
  static const _serviceId = 'service_zbrywxk';
  static const _templateId = 'template_jrjmfvv';
  static const _publicKey = 'DyJC-8JAWY6IL0yV3';

  static const _endpoint = 'https://api.emailjs.com/api/v1.0/email/send';
  static const _validFor = Duration(minutes: 10);

  String? _code;
  String? _email;
  DateTime? _expiresAt;

  Future<void> sendCode(String email) async {
    final code = (Random.secure().nextInt(900000) + 100000).toString();

    http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse(_endpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'service_id': _serviceId,
              'template_id': _templateId,
              'user_id': _publicKey,
              'template_params': {
                'to_email': email,
                'passcode': code,
              },
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw EmailCodeFailure('Sending the code took too long. Try again.');
    } catch (_) {
      throw EmailCodeFailure('No internet connection. Please try again.');
    }

    if (response.statusCode != 200) {
      throw EmailCodeFailure(
        'Could not send the code (error ${response.statusCode}).',
      );
    }

    _code = code;
    _email = email.trim().toLowerCase();
    _expiresAt = DateTime.now().add(_validFor);
  }

  /// True if [code] is the last code sent to [email] and not expired.
  bool verify(String email, String code) {
    final expiresAt = _expiresAt;
    if (_code == null || expiresAt == null) return false;
    if (DateTime.now().isAfter(expiresAt)) return false;
    return _email == email.trim().toLowerCase() && _code == code.trim();
  }

  void clear() {
    _code = null;
    _email = null;
    _expiresAt = null;
  }
}
