import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/core/usecases/usecase.dart';
import 'package:artesanias_andinas/features/location/domain/entities/location_entity.dart';
import 'package:artesanias_andinas/features/location/domain/repositories/location_repository.dart';
import 'package:artesanias_andinas/features/location/domain/usecases/get_current_location_usecase.dart';
import 'package:artesanias_andinas/features/location/domain/usecases/watch_location_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'location_test.mocks.dart';

@GenerateMocks([LocationRepository])
void main() {
  late MockLocationRepository mockRepository;
  late GetCurrentLocationUseCase getCurrentUseCase;
  late WatchLocationUseCase watchUseCase;

  final tLocation = LocationEntity(
    latitude: -13.5319,
    longitude: -71.9675,
    accuracy: 12.5,
    altitude: 3399,
    speed: 0,
    timestamp: DateTime(2026, 5, 14),
  );

  setUp(() {
    mockRepository = MockLocationRepository();
    getCurrentUseCase = GetCurrentLocationUseCase(
      repository: mockRepository,
    );
    watchUseCase = WatchLocationUseCase(
      repository: mockRepository,
    );
  });

  group('LocationEntity - reglas de negocio', () {
    test('isAccurate retorna true si accuracy es menor o igual a 50 metros',
        () {
      expect(tLocation.isAccurate, isTrue);
    });

    test('isAccurate retorna false si accuracy supera 50 metros', () {
      final imprecise = LocationEntity(
        latitude: -13.5,
        longitude: -71.9,
        accuracy: 120,
        timestamp: DateTime.now(),
      );

      expect(imprecise.isAccurate, isFalse);
    });

    test('isAccurate retorna false si accuracy es null', () {
      final unknownAccuracy = LocationEntity(
        latitude: -13.5,
        longitude: -71.9,
        timestamp: DateTime.now(),
      );

      expect(unknownAccuracy.isAccurate, isFalse);
    });

    test('isFresh retorna true si timestamp es reciente', () {
      final fresh = LocationEntity(
        latitude: -13.5,
        longitude: -71.9,
        timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
      );

      expect(fresh.isFresh, isTrue);
    });

    test('isFresh retorna false si timestamp supera 5 minutos', () {
      final stale = LocationEntity(
        latitude: -13.5,
        longitude: -71.9,
        timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      );

      expect(stale.isFresh, isFalse);
    });

    test('copyWith crea una nueva ubicacion con campos modificados', () {
      final updated = tLocation.copyWith(
        latitude: -13.5320,
        longitude: -71.9680,
      );

      expect(updated.latitude, -13.5320);
      expect(updated.longitude, -71.9680);
      expect(updated.accuracy, tLocation.accuracy);
    });
  });

  group('GetCurrentLocationUseCase', () {
    test('retorna LocationEntity cuando el repositorio tiene exito', () async {
      when(mockRepository.getCurrentLocation()).thenAnswer(
        (_) async => Right(tLocation),
      );

      final result = await getCurrentUseCase(NoParams());

      expect(result, Right(tLocation));
      verify(mockRepository.getCurrentLocation()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('retorna LocationFailure cuando el repositorio falla', () async {
      const failure = LocationFailure(message: 'GPS no disponible');
      when(mockRepository.getCurrentLocation()).thenAnswer(
        (_) async => const Left(failure),
      );

      final result = await getCurrentUseCase(NoParams());

      expect(result, const Left(failure));
    });
  });

  group('WatchLocationUseCase - Stream', () {
    test('retorna Stream de LocationEntity cuando hay emisiones', () async {
      final locations = [
        tLocation,
        tLocation.copyWith(latitude: -13.5320, longitude: -71.9680),
      ];

      when(mockRepository.watchLocation()).thenAnswer(
        (_) => Stream.fromIterable(
          locations.map<Either<Failure, LocationEntity>>((location) {
            return Right(location);
          }),
        ),
      );

      final emitted = await watchUseCase().toList();

      expect(emitted.length, 2);
      expect(emitted[0], Right(locations[0]));
      expect(emitted[1], Right(locations[1]));
    });

    test('retorna Stream vacio cuando el repositorio no emite', () async {
      when(mockRepository.watchLocation()).thenAnswer(
        (_) => const Stream.empty(),
      );

      final emitted = await watchUseCase().toList();

      expect(emitted, isEmpty);
    });
  });

  group('Gestion de permisos', () {
    test('checkLocationPermission retorna true cuando esta concedido',
        () async {
      when(mockRepository.checkLocationPermission()).thenAnswer(
        (_) async => const Right(true),
      );

      final result = await mockRepository.checkLocationPermission();

      expect(result, const Right(true));
    });

    test('requestLocationPermission retorna false cuando se deniega',
        () async {
      when(mockRepository.requestLocationPermission()).thenAnswer(
        (_) async => const Right(false),
      );

      final result = await mockRepository.requestLocationPermission();

      expect(result, const Right(false));
    });
  });
}
