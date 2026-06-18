import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/permissions/permission_service.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_datasource.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationDataSource dataSource;

  const LocationRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, LocationEntity>> getCurrentLocation() async {
    try {
      final model = await dataSource.getCurrentLocation();
      return Right(model);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(message: e.message));
    } on LocationException catch (e) {
      return Left(LocationFailure(message: e.message));
    } catch (e) {
      return Left(LocationFailure(message: e.toString()));
    }
  }

  @override
  Stream<Either<Failure, LocationEntity>> watchLocation() async* {
    try {
      await for (final model in dataSource.watchLocation()) {
        yield Right(model);
      }
    } on PermissionException catch (e) {
      yield Left(PermissionFailure(message: e.message));
    } on LocationException catch (e) {
      yield Left(LocationFailure(message: e.message));
    } catch (e) {
      yield Left(LocationFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> checkLocationPermission() async {
    final result = await checkLocationPermissionStatus();
    return result.map((status) => status.canUsePermission);
  }

  @override
  Future<Either<Failure, bool>> requestLocationPermission() async {
    final result = await requestLocationPermissionStatus();
    return result.map((status) => status.canUsePermission);
  }

  @override
  Future<Either<Failure, AppPermissionStatus>>
      checkLocationPermissionStatus() async {
    try {
      final status = await dataSource.checkPermissionStatus();
      return Right(status);
    } catch (e) {
      return Left(PermissionFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppPermissionStatus>>
      requestLocationPermissionStatus() async {
    try {
      final status = await dataSource.requestPermissionStatus();
      return Right(status);
    } catch (e) {
      return Left(PermissionFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> openLocationSettings() async {
    try {
      final opened = await dataSource.openLocationSettings();
      return Right(opened);
    } catch (e) {
      return Left(PermissionFailure(message: e.toString()));
    }
  }
}
