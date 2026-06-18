import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/features/auth/data/datasources/biometric_datasource.dart';
import 'package:artesanias_andinas/features/camera/domain/entities/captured_photo_entity.dart';
import 'package:artesanias_andinas/features/camera/domain/repositories/camera_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mockito/mockito.dart';

class MockCameraRepository extends Mock implements CameraRepository {
  @override
  Future<Either<Failure, CapturedPhotoEntity>> takePhoto() {
    return super.noSuchMethod(
      Invocation.method(#takePhoto, []),
      returnValue: Future<Either<Failure, CapturedPhotoEntity>>.value(
        const Left(CameraFailure(message: 'Missing stub')),
      ),
      returnValueForMissingStub:
          Future<Either<Failure, CapturedPhotoEntity>>.value(
        const Left(CameraFailure(message: 'Missing stub')),
      ),
    ) as Future<Either<Failure, CapturedPhotoEntity>>;
  }

  @override
  Future<Either<Failure, CapturedPhotoEntity>> pickFromGallery() {
    return super.noSuchMethod(
      Invocation.method(#pickFromGallery, []),
      returnValue: Future<Either<Failure, CapturedPhotoEntity>>.value(
        const Left(CameraFailure(message: 'Missing stub')),
      ),
      returnValueForMissingStub:
          Future<Either<Failure, CapturedPhotoEntity>>.value(
        const Left(CameraFailure(message: 'Missing stub')),
      ),
    ) as Future<Either<Failure, CapturedPhotoEntity>>;
  }

  @override
  Future<Either<Failure, bool>> checkCameraPermission() {
    return super.noSuchMethod(
      Invocation.method(#checkCameraPermission, []),
      returnValue: Future<Either<Failure, bool>>.value(const Right(false)),
      returnValueForMissingStub:
          Future<Either<Failure, bool>>.value(const Right(false)),
    ) as Future<Either<Failure, bool>>;
  }

  @override
  Future<Either<Failure, bool>> requestCameraPermission() {
    return super.noSuchMethod(
      Invocation.method(#requestCameraPermission, []),
      returnValue: Future<Either<Failure, bool>>.value(const Right(false)),
      returnValueForMissingStub:
          Future<Either<Failure, bool>>.value(const Right(false)),
    ) as Future<Either<Failure, bool>>;
  }
}

class MockBiometricDataSource extends Mock implements BiometricDataSource {
  @override
  Future<bool> isBiometricAvailable() {
    return super.noSuchMethod(
      Invocation.method(#isBiometricAvailable, []),
      returnValue: Future<bool>.value(false),
      returnValueForMissingStub: Future<bool>.value(false),
    ) as Future<bool>;
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() {
    return super.noSuchMethod(
      Invocation.method(#getAvailableBiometrics, []),
      returnValue: Future<List<BiometricType>>.value(const []),
      returnValueForMissingStub: Future<List<BiometricType>>.value(const []),
    ) as Future<List<BiometricType>>;
  }

  @override
  Future<bool> authenticate({required String reason}) {
    return super.noSuchMethod(
      Invocation.method(#authenticate, [], {#reason: reason}),
      returnValue: Future<bool>.value(false),
      returnValueForMissingStub: Future<bool>.value(false),
    ) as Future<bool>;
  }
}
