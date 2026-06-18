import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/permissions/permission_service.dart';
import '../entities/location_entity.dart';

abstract class LocationRepository {
  Future<Either<Failure, LocationEntity>> getCurrentLocation();

  Stream<Either<Failure, LocationEntity>> watchLocation();

  Future<Either<Failure, bool>> checkLocationPermission();

  Future<Either<Failure, bool>> requestLocationPermission();

  Future<Either<Failure, AppPermissionStatus>> checkLocationPermissionStatus();

  Future<Either<Failure, AppPermissionStatus>> requestLocationPermissionStatus();

  Future<Either<Failure, bool>> openLocationSettings();
}
