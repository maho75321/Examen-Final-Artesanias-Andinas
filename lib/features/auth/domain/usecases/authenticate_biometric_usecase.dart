import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../data/datasources/biometric_datasource.dart';

class AuthenticateBiometricParams {
  final String reason;

  const AuthenticateBiometricParams({required this.reason});
}

class AuthenticateBiometricUseCase {
  final BiometricDataSource dataSource;

  const AuthenticateBiometricUseCase({required this.dataSource});

  Future<Either<Failure, bool>> call(
    AuthenticateBiometricParams params,
  ) async {
    try {
      final available = await dataSource.isBiometricAvailable();
      if (!available) {
        return const Left(
          BiometricFailure(
            message: 'Biometria no disponible en este dispositivo',
          ),
        );
      }

      final authenticated = await dataSource.authenticate(
        reason: params.reason,
      );
      return Right(authenticated);
    } catch (e) {
      return Left(BiometricFailure(message: e.toString()));
    }
  }
}
