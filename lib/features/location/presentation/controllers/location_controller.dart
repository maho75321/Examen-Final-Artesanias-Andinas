import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/permissions/permission_service.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/usecases/get_current_location_usecase.dart';
import '../../domain/usecases/watch_location_usecase.dart';

enum LocationPermStatus {
  initial,
  requesting,
  granted,
  denied,
  permanentlyDenied,
  restricted,
  limited,
  provisional,
}

extension LocationPermStatusX on LocationPermStatus {
  bool get canUseLocation =>
      this == LocationPermStatus.granted ||
      this == LocationPermStatus.limited ||
      this == LocationPermStatus.provisional;
}

final locationPermProvider =
    StateNotifierProvider<LocationPermNotifier, LocationPermStatus>(
  (ref) => LocationPermNotifier(sl<LocationRepository>()),
);

class LocationPermNotifier extends StateNotifier<LocationPermStatus> {
  final LocationRepository _repository;

  LocationPermNotifier(this._repository) : super(LocationPermStatus.initial);

  Future<void> checkAndRequest() async {
    state = LocationPermStatus.requesting;

    final result = await _repository.checkLocationPermissionStatus();
    await result.fold(
      (_) async {
        state = LocationPermStatus.denied;
      },
      (status) async {
        final mapped = _mapPermission(status);
        if (mapped.canUseLocation ||
            mapped == LocationPermStatus.permanentlyDenied ||
            mapped == LocationPermStatus.restricted) {
          state = mapped;
          return;
        }

        await requestPermission();
      },
    );
  }

  Future<void> requestPermission() async {
    state = LocationPermStatus.requesting;

    final result = await _repository.requestLocationPermissionStatus();
    result.fold(
      (_) => state = LocationPermStatus.denied,
      (status) => state = _mapPermission(status),
    );
  }

  Future<void> openSettings() async {
    await _repository.openLocationSettings();
    await checkAndRequest();
  }

  LocationPermStatus _mapPermission(AppPermissionStatus status) {
    switch (status) {
      case AppPermissionStatus.granted:
        return LocationPermStatus.granted;
      case AppPermissionStatus.denied:
        return LocationPermStatus.denied;
      case AppPermissionStatus.permanentlyDenied:
        return LocationPermStatus.permanentlyDenied;
      case AppPermissionStatus.restricted:
        return LocationPermStatus.restricted;
      case AppPermissionStatus.limited:
        return LocationPermStatus.limited;
      case AppPermissionStatus.provisional:
        return LocationPermStatus.provisional;
    }
  }
}

final currentLocationProvider = AsyncNotifierProvider.autoDispose<
    CurrentLocationController, LocationEntity?>(
  CurrentLocationController.new,
);

class CurrentLocationController
    extends AutoDisposeAsyncNotifier<LocationEntity?> {
  @override
  Future<LocationEntity?> build() async {
    final permStatus = ref.watch(locationPermProvider);
    if (!permStatus.canUseLocation) return null;

    final useCase = sl<GetCurrentLocationUseCase>();
    final result = await useCase(NoParams());

    return result.fold(
      (failure) => throw Exception(failure.message),
      (location) => location,
    );
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final locationStreamProvider =
    StreamProvider.autoDispose<LocationEntity>((ref) {
  final permStatus = ref.watch(locationPermProvider);
  if (!permStatus.canUseLocation) {
    return const Stream<LocationEntity>.empty();
  }

  final useCase = sl<WatchLocationUseCase>();
  return useCase().map(
    (either) => either.fold(
      (failure) => throw Exception(failure.message),
      (location) => location,
    ),
  );
});

final locationHistoryProvider =
    StateProvider<List<LocationEntity>>((ref) => []);
