import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';

/// Minimaler Anmeldebildschirm für die Auth-Grundstruktur.
///
/// Kein fachliches Onboarding (das ist Phase 2) — ausschließlich der
/// technische Einstiegspunkt in den passwordlosen E-Mail-Login.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _emailController = TextEditingController();
  bool _linkSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    await ref.read(authRepositoryProvider).signInWithEmailOtp(email);
    if (mounted) setState(() => _linkSent = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mein Lebensplan',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              if (_linkSent)
                const Text('Prüfe dein E-Mail-Postfach für den Anmeldelink.')
              else ...[
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'E-Mail'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _sendLink,
                  child: const Text('Anmelden'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
