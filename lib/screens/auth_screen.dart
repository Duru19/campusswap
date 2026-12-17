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
                      validator: (v) => (v ?? '').isEmpty
                          ? 'Password is required'
                          : null,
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
