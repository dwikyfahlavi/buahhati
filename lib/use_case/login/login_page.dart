// ignore_for_file: use_build_context_synchronously

import 'package:buah_hati/data/services/navigation_service.dart';
import 'package:buah_hati/utils/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _auth = FirebaseAuth.instance;
  final _googleSignIn = GoogleSignIn();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _loading = false;

  Future<void> _setLoading(bool value) async {
    if (!mounted) return;
    setState(() => _loading = value);
  }

  void _showMessage(String message, {Color? backgroundColor}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ),
    );
  }

  Future<void> _signInWithEmail() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    await _setLoading(true);
    try {
      final userCred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _showMessage(
          'Welcome, ${userCred.user?.displayName ?? userCred.user?.email}',
          backgroundColor: Colors.green);
      NavigationService.pushAndRemoveUntil(AppRoutes.home);
      // Navigate or update UI as needed
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Authentication error',
          backgroundColor: Colors.red);
    } catch (e) {
      _showMessage('Unknown error: $e', backgroundColor: Colors.red);
    } finally {
      await _setLoading(false);
    }
  }

  Future<void> _signOut() async {
    await _setLoading(true);
    try {
      await _auth.signOut();
      try {
        await _googleSignIn.signOut();
      } catch (_) {}
      _showMessage('Signed out', backgroundColor: Colors.blueGrey);
    } catch (e) {
      _showMessage('Sign out error: $e', backgroundColor: Colors.red);
    } finally {
      await _setLoading(false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _buildEmailForm(ThemeData theme) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _emailController,
            autofillHints: const [AutofillHints.email],
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (v) {
              final s = v?.trim() ?? '';
              if (s.isEmpty) return 'Enter your email';
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(s)) {
                return 'Invalid email';
              }
              return null;
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: theme.colorScheme.surface,
              prefixIcon: const Icon(Icons.email_outlined),
              labelText: 'Email',
              border: border,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            textInputAction: TextInputAction.done,
            validator: (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
            decoration: InputDecoration(
              filled: true,
              fillColor: theme.colorScheme.surface,
              prefixIcon: const Icon(Icons.lock_outline),
              labelText: 'Password',
              border: border,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _signInWithEmail,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 2,
              ),
              child: const Text('Sign in'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final theme = Theme.of(context);
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary.withOpacity(0.12),
                  theme.colorScheme.surface
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header
                        Row(
                          children: [
                            const SizedBox(width: 6),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Welcome back',
                                    style: theme.textTheme.titleLarge),
                                const SizedBox(height: 4),
                                Text('Sign in to continue',
                                    style: theme.textTheme.bodySmall),
                              ],
                            ),
                            const Spacer(),
                            if (user != null)
                              IconButton(
                                tooltip: 'Sign out',
                                onPressed: _loading ? null : _signOut,
                                icon: const Icon(Icons.logout_outlined),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        // Form
                        _buildEmailForm(theme),
                        const SizedBox(height: 12),
                        // Divider
                        Row(
                          children: [
                            Expanded(child: Divider(color: theme.dividerColor)),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child:
                                  Text('OR', style: theme.textTheme.bodySmall),
                            ),
                            Expanded(child: Divider(color: theme.dividerColor)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Don't have an account?",
                                style: theme.textTheme.bodySmall),
                            TextButton(
                              onPressed: _loading
                                  ? null
                                  : () => NavigationService.push(
                                      AppRoutes.register),
                              child: const Text('Create account'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Loading overlay
          if (_loading)
            Positioned.fill(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _loading ? 1 : 0,
                child: Container(
                  color: Colors.black45,
                  child: const Center(
                    child: SizedBox(
                      width: 72,
                      height: 72,
                      child: Card(
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(12))),
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
