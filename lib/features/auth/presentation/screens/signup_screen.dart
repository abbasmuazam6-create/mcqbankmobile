import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_form_field.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _agreedToTerms = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      setState(() => _error = 'Please agree to the terms to continue.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final cleanName = _nameCtrl.text.trim();
      await ref.read(authRepositoryProvider).signUp(
        name: cleanName,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        agreedToTerms: _agreedToTerms,
      );

      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null && cleanName.isNotEmpty) {
        await fbUser.updateDisplayName(cleanName);
      }

      // Best-effort: signing in succeeded, so a sync problem (offline, rules)
      // must not be reported as a login failure. main.dart also syncs on auth.
      try {
        await ref.read(syncEngineProvider).syncNow();
      } catch (_) {}
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = switch (e.code) {
          'email-already-in-use' => 'An account with this email already exists. Try signing in.',
          'weak-password' => 'Please choose a stronger password (6+ characters).',
          'invalid-email' => 'That email address does not look right.',
          'network-request-failed' => 'No internet connection. Please check your network.',
          _ => e.message ?? 'Registration failed (${e.code})',
        };
      });
    } on FirebaseException catch (e) {
      setState(() => _error = e.message ?? 'Firestore profile error (${e.code})');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Student Account')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthFormField(
                    controller: _nameCtrl,
                    icon: Icons.person_outline,
                    label: 'Full Name',
                    autofillHints: const [AutofillHints.name],
                    validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  AuthFormField(
                    controller: _emailCtrl,
                    icon: Icons.mail_outline,
                    label: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: (v) =>
                    (v == null || !v.trim().contains('@'))
                        ? 'Enter a valid email'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  AuthFormField(
                    controller: _passwordCtrl,
                    icon: Icons.lock_outline,
                    label: 'Password',
                    obscureText: true,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: (v) =>
                    (v == null || v.length < 6)
                        ? 'Minimum 6 characters'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _agreedToTerms,
                    onChanged: (v) => setState(() => _agreedToTerms = v ?? false),
                    title: const Text('I agree to the terms of use'),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _loading ? null : _onSignup,
                    child: _loading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Text('Create account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}