import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/firebase_user_entity.dart';
import '../../domain/usecases/firebase_auth_usecases.dart';
import '../../../../core/providers/firebase_providers.dart';

final firebaseAuthControllerProvider =
    AsyncNotifierProvider<FirebaseAuthController, FirebaseUserEntity?>(
  FirebaseAuthController.new,
);

class FirebaseAuthController extends AsyncNotifier<FirebaseUserEntity?> {
  late final SignInWithGoogleUseCase _google;

  late final SignInWithAppleUseCase _apple;

  late final SignOutUseCase _signOut;

  @override
  Future<FirebaseUserEntity?> build() async {
    _google = sl<SignInWithGoogleUseCase>();

    _apple = sl<SignInWithAppleUseCase>();

    _signOut = sl<SignOutUseCase>();

    final user = ref.watch(authStateProvider).valueOrNull;

    if (user == null) return null;

    final token = await user.getIdToken() ?? '';

    return FirebaseUserEntity(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
      provider: _parseProvider(user),
      idToken: token,
    );
  }

  Future<String?> signInWithGoogle() async {
    state = const AsyncLoading();

    final result = await _google(NoParams());

    return result.fold(
      (failure) {
        state = const AsyncData(null);
        return failure.message;
      },
      (user) {
        ref.read(sessionUnlockedProvider.notifier).state = true;
        state = AsyncData(user);
        return null;
      },
    );
  }

  Future<String?> signInWithApple() async {
    state = const AsyncLoading();

    final result = await _apple(NoParams());

    return result.fold(
      (failure) {
        state = const AsyncData(null);
        return failure.message;
      },
      (user) {
        ref.read(sessionUnlockedProvider.notifier).state = true;
        state = AsyncData(user);
        return null;
      },
    );
  }

  Future<void> signOut() async {
    await _signOut(NoParams());

    ref.read(sessionUnlockedProvider.notifier).state = false;

    state = const AsyncData(null);
  }

  LoginProvider _parseProvider(User user) {
    final id =
        user.providerData.isNotEmpty ? user.providerData.first.providerId : '';

    switch (id) {
      case 'google.com':
        return LoginProvider.google;
      case 'apple.com':
        return LoginProvider.apple;
      default:
        return LoginProvider.anonymous;
    }
  }
}
