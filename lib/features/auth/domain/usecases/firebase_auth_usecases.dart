// =============================================================================
//  lib/features/auth/domain/usecases/firebase_auth_usecases.dart
//  LAB 15 — Use Cases de Firebase Auth
// =============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/firebase_user_entity.dart';
import '../repositories/firebase_auth_repository.dart';

// ── Sign In with Google ───────────────────────────────────────────────────
class SignInWithGoogleUseCase
    implements UseCase<FirebaseUserEntity, NoParams> {
  final FirebaseAuthRepository repository;
  const SignInWithGoogleUseCase({required this.repository});

  @override
  Future<Either<Failure, FirebaseUserEntity>> call(NoParams params) =>
      repository.signInWithGoogle();
}

// ── Sign In with Apple ────────────────────────────────────────────────────
class SignInWithAppleUseCase
    implements UseCase<FirebaseUserEntity, NoParams> {
  final FirebaseAuthRepository repository;
  const SignInWithAppleUseCase({required this.repository});

  @override
  Future<Either<Failure, FirebaseUserEntity>> call(NoParams params) =>
      repository.signInWithApple();
}

// ── Sign Out ──────────────────────────────────────────────────────────────
class SignOutUseCase implements UseCase<void, NoParams> {
  final FirebaseAuthRepository repository;
  const SignOutUseCase({required this.repository});

  @override
  Future<Either<Failure, void>> call(NoParams params) =>
      repository.signOut();
}
