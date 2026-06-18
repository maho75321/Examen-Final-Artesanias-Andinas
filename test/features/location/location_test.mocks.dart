import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/core/permissions/permission_service.dart';
import 'package:artesanias_andinas/features/location/domain/entities/location_entity.dart';
import 'package:artesanias_andinas/features/location/domain/repositories/location_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:mockito/mockito.dart';

class MockLocationRepository extends Mock implements LocationRepository {
  @override
  Future<Either<Failure, LocationEntity>> getCurrentLocation() {
    return super.noSuchMethod(
      Invocation.method(#getCurrentLocation, []),
      returnValue: Future<Either<Failure, LocationEntity>>.value(
        const Left(LocationFailure(message: 'Missing stub')),
      ),
      returnValueForMissingStub:
          Future<Either<Failure, LocationEntity>>.value(
        const Left(LocationFailure(message: 'Missing stub')),
      ),
    ) as Future<Either<Failure, LocationEntity>>;
  }

  @override
  Stream<Either<Failure, LocationEntity>> watchLocation() {
    return super.noSuchMethod(
      Invocation.method(#watchLocation, []),
      returnValue: const Stream<Either<Failure, LocationEntity>>.empty(),
      returnValueForMissingStub:
          const Stream<Either<Failure, LocationEntity>>.empty(),
    ) as Stream<Either<Failure, LocationEntity>>;
  }

  @override
  Future<Either<Failure, bool>> checkLocationPermission() {
    return super.noSuchMethod(
      Invocation.method(#checkLocationPermission, []),
      returnValue: Future<Either<Failure, bool>>.value(const Right(false)),
      returnValueForMissingStub:
          Future<Either<Failure, bool>>.value(const Right(false)),
    ) as Future<Either<Failure, bool>>;
  }

  @override
  Future<Either<Failure, bool>> requestLocationPermission() {
    return super.noSuchMethod(
      Invocation.method(#requestLocationPermission, []),
      returnValue: Future<Either<Failure, bool>>.value(const Right(false)),
      returnValueForMissingStub:
          Future<Either<Failure, bool>>.value(const Right(false)),
    ) as Future<Either<Failure, bool>>;
  }

  @override
  Future<Either<Failure, AppPermissionStatus>>
      checkLocationPermissionStatus() {
    return super.noSuchMethod(
      Invocation.method(#checkLocationPermissionStatus, []),
      returnValue: Future<Either<Failure, AppPermissionStatus>>.value(
        const Right(AppPermissionStatus.denied),
      ),
      returnValueForMissingStub:
          Future<Either<Failure, AppPermissionStatus>>.value(
        const Right(AppPermissionStatus.denied),
      ),
    ) as Future<Either<Failure, AppPermissionStatus>>;
  }

  @override
  Future<Either<Failure, AppPermissionStatus>>
      requestLocationPermissionStatus() {
    return super.noSuchMethod(
      Invocation.method(#requestLocationPermissionStatus, []),
      returnValue: Future<Either<Failure, AppPermissionStatus>>.value(
        const Right(AppPermissionStatus.denied),
      ),
      returnValueForMissingStub:
          Future<Either<Failure, AppPermissionStatus>>.value(
        const Right(AppPermissionStatus.denied),
      ),
    ) as Future<Either<Failure, AppPermissionStatus>>;
  }

  @override
  Future<Either<Failure, bool>> openLocationSettings() {
    return super.noSuchMethod(
      Invocation.method(#openLocationSettings, []),
      returnValue: Future<Either<Failure, bool>>.value(const Right(false)),
      returnValueForMissingStub:
          Future<Either<Failure, bool>>.value(const Right(false)),
    ) as Future<Either<Failure, bool>>;
  }
}
