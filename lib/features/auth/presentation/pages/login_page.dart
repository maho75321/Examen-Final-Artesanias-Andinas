import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/firebase_providers.dart';
import '../controllers/auth_controller.dart';
import '../widgets/biometric_button.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool _loading = false;
  String? _error;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final error = await ref
        .read(firebaseAuthControllerProvider.notifier)
        .signInWithGoogle();

    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    context.go('/products');
  }

  Future<void> _signInWithApple() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final error = await ref
        .read(firebaseAuthControllerProvider.notifier)
        .signInWithApple();

    if (!mounted) return;
    setState(() => _loading = false);

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    context.go('/products');
  }

  @override
  Widget build(BuildContext context) {
    final hasExistingSession = ref.watch(currentFirebaseUserProvider) != null;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              const Icon(
                Icons.shopping_bag_outlined,
                size: 80,
                color: Color(0xFF8B4513),
              ),
              const SizedBox(height: 16),
              Text(
                'Artesanias Andinas',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF8B4513),
                    ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Cusco, Peru',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 48),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.brown.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Ingresa con tu cuenta para explorar artesanias autenticas '
                  'de las comunidades andinas del Cusco.',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.5),
                ),
              ),
              const SizedBox(height: 36),
              if (_error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              _SocialSignInButton(
                onPressed: _loading ? null : _signInWithGoogle,
                loading: _loading,
                icon: const _GoogleIcon(),
                label: 'Continuar con Google',
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
                borderColor: Colors.grey.shade300,
              ),
              const SizedBox(height: 12),
              if (Platform.isIOS || Platform.isMacOS)
                _SocialSignInButton(
                  onPressed: _loading ? null : _signInWithApple,
                  loading: _loading,
                  icon: const Icon(Icons.apple, color: Colors.white),
                  label: 'Continuar con Apple',
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                ),
              if (hasExistingSession)
                BiometricButton(
                  onSuccess: () {
                    ref.read(sessionUnlockedProvider.notifier).state = true;
                    context.go('/products');
                  },
                ),
              const SizedBox(height: 24),
              Text(
                'Al continuar, aceptas que tus datos se usan para '
                'personalizar tu experiencia en Artesanias Andinas.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool loading;
  final Widget icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;

  const _SocialSignInButton({
    required this.onPressed,
    required this.loading,
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          side: BorderSide(color: borderColor ?? backgroundColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foregroundColor,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(width: 12),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.g_mobiledata,
      color: Color(0xFF4285F4),
      size: 28,
    );
  }
}
