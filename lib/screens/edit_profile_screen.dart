import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/firestore_write.dart';

// SCREEN 14: EDIT PROFILE

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController name;
  late final TextEditingController phone;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    name = TextEditingController(text: user?.name ?? '');
    phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return; // ignore repeated quick taps
    if (!formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => saving = true);
    try {
      final synced = await auth.updateProfile(
        name: name.text.trim(),
        phone: phone.text.trim(),
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(synced ? 'Profile updated.' : offlineSavedMessage),
        ),
      );
      navigator.pop();
    } catch (_) {
      if (mounted) setState(() => saving = false);
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Could not update the profile. Try again.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthProvider>().user?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            TextFormField(
              initialValue: email,
              enabled: false,
              decoration: const InputDecoration(labelText: 'University email'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: name,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phone,
              keyboardType: TextInputType.phone,
              maxLength: 15,
              decoration: const InputDecoration(labelText: 'Phone (optional)'),
              validator: (v) {
                final text = (v ?? '').trim();
                if (text.isEmpty) return null;
                return RegExp(r'^\+?[0-9 ]{7,15}$').hasMatch(text)
                    ? null
                    : 'Enter a valid phone number';
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: saving ? null : save,
              child: saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
