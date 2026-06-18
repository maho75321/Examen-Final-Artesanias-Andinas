import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/firebase_user_entity.dart';
import '../../domain/repositories/firebase_auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class FirebaseAuthRepositoryImpl implements FirebaseAuthRepository {
  final FirebaseAuthDataSource _dataSource;

  const FirebaseAuthRepositoryImpl(this._dataSource);

  @override
  Stream<FirebaseUserEntity?> get authStateChanges =>
      _dataSource.authStateChanges.asyncMap((user) async {
        if (user == null) {
          return null;
        }
        return _toEntity(user);
      });

  @override
  Future<Either<Failure, FirebaseUserEntity>> signInWithGoogle() async {
    try {
      final credential = await _dataSource.signInWithGoogle();

      if (credential?.user == null) {
        return const Left(
          AuthFailure(
            message: 'Login cancelado',
          ),
        );
      }

      return Right(
        await _toEntity(credential!.user!),
      );
    } on ServerException catch (e) {
      return Left(
        AuthFailure(message: e.message),
      );
    }
  }

  @override
  Future<Either<Failure, FirebaseUserEntity>> signInWithApple() async {
    try {
      final credential = await _dataSource.signInWithApple();

      if (credential?.user == null) {
        return const Left(
          AuthFailure(
            message: 'Login cancelado',
          ),
        );
      }

      return Right(
        await _toEntity(credential!.user!),
      );
    } on ServerException catch (e) {
      return Left(
        AuthFailure(message: e.message),
      );
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    await _dataSource.signOut();
    return const Right(null);
  }

  @override
  FirebaseUserEntity? get currentUser {
    final user = _dataSource.currentUser;

    if (user == null) return null;

    return FirebaseUserEntity(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Usuario',
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
      provider: _parseProvider(user),
      idToken: '',
    );
  }

  Future<FirebaseUserEntity> _toEntity(
    User user,
  ) async {
    final token = await user.getIdToken() ?? '';

    return FirebaseUserEntity(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Usuario',
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
      provider: _parseProvider(user),
      idToken: token,
    );
  }

  LoginProvider _parseProvider(User user) {
    final id =
        user.providerData.isNotEmpty ? user.providerData.first.providerId : '';

    switch (id) {
      case 'google.com':
        return LoginProvider.google;
      case 'apple.com':
        return LoginProvider.apple;
      case 'password':
        return LoginProvider.email;
      default:
        return LoginProvider.anonymous;
    }
  }
}
