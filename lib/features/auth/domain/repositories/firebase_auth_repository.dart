// =============================================================================
//  lib/features/auth/domain/repositories/firebase_auth_repository.dart
// =============================================================================

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/firebase_user_entity.dart';

abstract class FirebaseAuthRepository {
  Stream<FirebaseUserEntity?> get authStateChanges;
  Future<Either<Failure, FirebaseUserEntity>> signInWithGoogle();
  Future<Either<Failure, FirebaseUserEntity>> signInWithApple();
  Future<Either<Failure, void>>               signOut();
  FirebaseUserEntity?                          get currentUser;
}
