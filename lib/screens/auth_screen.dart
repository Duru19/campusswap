import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/ui_helpers.dart';

// SCREEN 1: LOGIN
// SCREEN 2: SIGN UP

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool signUp = false; // local UI state only
  final formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final phone = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    // Taken before the await: after a successful login this screen is
    // replaced, but the app-wide messenger can still show the SnackBar.
    final messenger = ScaffoldMessenger.of(context);
    final userEmail = email.text.trim().toLowerCase();
    final wasSignUp = signUp;

    if (signUp) {
      // Step 1: send a 6-digit code to the email address.
      final sendError = await auth.sendSignUpCode(userEmail);
      if (sendError != null) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            content: Text(sendError),
            backgroundColor: Colors.red.shade700,
          ),
        );
        return;
      }
      if (!mounted) return;

      // Step 2: the user types the code from the email.
      final verified = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _CodeDialog(email: userEmail),
      );
      if (verified != true) return;
    }

    // Step 3: create the account (sign up) or log in.
    final error = signUp
        ? await auth.signUp(
            name: name.text.trim(),
            email: userEmail,
            password: password.text,
            phone: phone.text.trim(),
          )
        : await auth.signIn(userEmail, password.text);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          error ??
              (wasSignUp ? 'Account created. Welcome!' : 'Welcome back!'),
        ),
        backgroundColor: error != null ? Colors.red.shade700 : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AuthProvider>().isBusy;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const CircleAvatar(
                      radius: 38,
                      backgroundColor: primary,
                      child: Text(
                        'CS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      signUp ? 'Create Account' : 'CampusSwap',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (!signUp)
                      const Text(
                        'Swap on campus',
                        textAlign: TextAlign.center,
                      ),
                    const SizedBox(height: 30),
                    if (signUp) ...[
                      TextFormField(
                        controller: name,
                        decoration: const InputDecoration(
                          labelText: 'Full name',
                        ),
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? 'Name is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'University email',
                        hintText: 'name@sabanciuniv.edu',
                      ),
                      validator: (v) => validEmail(v ?? '')
                          ? null
                          : 'Enter a valid university email',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                      ),
                      validator: (v) {
                        final text = v ?? '';
                        if (text.isEmpty) return 'Password is required';
                        // Checked before the email code is sent, so the
                        // user does not find out only after verifying.
                        if (signUp && text.length < 6) {
                          return 'Use at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    if (signUp) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone (optional)',
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Text(signUp ? 'Sign Up' : 'Log In'),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () {
                              formKey.currentState?.reset();
                              setState(() => signUp = !signUp);
                            },
                      child: Text(
                        signUp
                            ? 'Already have an account? Log In'
                            : 'New here? Sign Up',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for the 6-digit code that was sent to [email].
class _CodeDialog extends StatefulWidget {
  const _CodeDialog({required this.email});

  final String email;

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final code = TextEditingController();
  String? error;
  bool resending = false;

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  void verify() {
    final ok =
        context.read<AuthProvider>().checkSignUpCode(widget.email, code.text);
    if (ok) {
      Navigator.pop(context, true);
    } else {
      setState(() => error = 'Wrong or expired code.');
    }
  }

  Future<void> resend() async {
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => resending = true);
    final sendError = await auth.sendSignUpCode(widget.email);
    if (!mounted) return;
    setState(() {
      resending = false;
      error = sendError;
    });
    if (sendError == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('A new code was sent.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Check your email'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('We sent a 6-digit code to ${widget.email}.'),
          const SizedBox(height: 12),
          TextField(
            controller: code,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: 'Verification code',
              errorText: error,
            ),
            onSubmitted: (_) => verify(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: resending ? null : resend,
          child: const Text('Resend'),
        ),
        FilledButton(
          onPressed: verify,
          child: const Text('Verify'),
        ),
      ],
    );
  }
}
