import 'package:permission_handler/permission_handler.dart';

enum AppPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  limited,
  provisional,
}

extension AppPermissionStatusX on AppPermissionStatus {
  bool get canUsePermission =>
      this == AppPermissionStatus.granted ||
      this == AppPermissionStatus.limited ||
      this == AppPermissionStatus.provisional;
}

abstract class PermissionService {
  Future<AppPermissionStatus> checkLocationWhenInUse();

  Future<AppPermissionStatus> requestLocationWhenInUse();

  Future<AppPermissionStatus> checkCamera();

  Future<AppPermissionStatus> requestCamera();

  Future<bool> openSettings();
}

class PermissionServiceImpl implements PermissionService {
  const PermissionServiceImpl();

  @override
  Future<AppPermissionStatus> checkLocationWhenInUse() async {
    final status = await Permission.locationWhenInUse.status;
    return _mapStatus(status);
  }

  @override
  Future<AppPermissionStatus> requestLocationWhenInUse() async {
    final status = await Permission.locationWhenInUse.request();
    return _mapStatus(status);
  }

  @override
  Future<AppPermissionStatus> checkCamera() async {
    final status = await Permission.camera.status;
    return _mapStatus(status);
  }

  @override
  Future<AppPermissionStatus> requestCamera() async {
    final status = await Permission.camera.request();
    return _mapStatus(status);
  }

  @override
  Future<bool> openSettings() => openAppSettings();

  AppPermissionStatus _mapStatus(PermissionStatus status) {
    if (status.isGranted) return AppPermissionStatus.granted;
    if (status.isPermanentlyDenied) {
      return AppPermissionStatus.permanentlyDenied;
    }
    if (status.isRestricted) return AppPermissionStatus.restricted;
    if (status.isLimited) return AppPermissionStatus.limited;
    if (status.isProvisional) return AppPermissionStatus.provisional;
    return AppPermissionStatus.denied;
  }
}
