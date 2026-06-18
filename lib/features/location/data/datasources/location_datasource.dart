import 'package:geolocator/geolocator.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/permissions/permission_service.dart';
import '../models/location_model.dart';

abstract class LocationDataSource {
  Future<LocationModel> getCurrentLocation();

  Stream<LocationModel> watchLocation();

  Future<AppPermissionStatus> checkPermissionStatus();

  Future<AppPermissionStatus> requestPermissionStatus();

  Future<bool> openLocationSettings();
}

class LocationDataSourceImpl implements LocationDataSource {
  final PermissionService permissionService;

  const LocationDataSourceImpl({required this.permissionService});

  @override
  Future<AppPermissionStatus> checkPermissionStatus() {
    return permissionService.checkLocationWhenInUse();
  }

  @override
  Future<AppPermissionStatus> requestPermissionStatus() async {
    final current = await permissionService.checkLocationWhenInUse();
    if (current.canUsePermission) return current;

    if (current == AppPermissionStatus.permanentlyDenied) {
      await permissionService.openSettings();
      return current;
    }

    final result = await permissionService.requestLocationWhenInUse();
    if (result == AppPermissionStatus.permanentlyDenied) {
      await permissionService.openSettings();
    }
    return result;
  }

  @override
  Future<bool> openLocationSettings() {
    return permissionService.openSettings();
  }

  @override
  Future<LocationModel> getCurrentLocation() async {
    await _ensureCanUseLocation();

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    return LocationModel.fromPosition(position);
  }

  @override
  Stream<LocationModel> watchLocation() async* {
    await _ensureCanUseLocation();

    yield* Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).map(LocationModel.fromPosition);
  }

  Future<void> _ensureCanUseLocation() async {
    final permission = await permissionService.checkLocationWhenInUse();
    if (!permission.canUsePermission) {
      throw const PermissionException(
        message: 'Permiso de ubicacion no concedido',
      );
    }

    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationException(
        message: 'El servicio de ubicacion esta desactivado',
      );
    }
  }
}
