import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/core/usecases/usecase.dart';
import 'package:artesanias_andinas/features/camera/domain/entities/captured_photo_entity.dart';
import 'package:artesanias_andinas/features/camera/domain/usecases/pick_from_gallery_usecase.dart';
import 'package:artesanias_andinas/features/camera/domain/usecases/take_photo_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mockito/mockito.dart';

import 'lab18_test.mocks.dart';

void main() {
  late MockCameraRepository mockCameraRepository;
  late MockBiometricDataSource mockBiometricDataSource;
  late TakePhotoUseCase takePhotoUseCase;
  late PickFromGalleryUseCase pickGalleryUseCase;

  final tPhoto = CapturedPhotoEntity(
    localPath: '/tmp/artesania_test.jpg',
    fileSizeBytes: 1024 * 512,
    capturedAt: DateTime(2026, 5, 16),
    source: PhotoSource.camera,
  );

  final tLargePhoto = CapturedPhotoEntity(
    localPath: '/tmp/artesania_large.jpg',
    fileSizeBytes: 1024 * 1024 * 8,
    capturedAt: DateTime(2026, 5, 16),
    source: PhotoSource.camera,
  );

  setUp(() {
    mockCameraRepository = MockCameraRepository();
    mockBiometricDataSource = MockBiometricDataSource();
    takePhotoUseCase = TakePhotoUseCase(repository: mockCameraRepository);
    pickGalleryUseCase =
        PickFromGalleryUseCase(repository: mockCameraRepository);
  });

  group('CapturedPhotoEntity - reglas de negocio', () {
    test('isWithinSizeLimit retorna true para foto de 512 KB', () {
      expect(tPhoto.isWithinSizeLimit, isTrue);
    });

    test('isWithinSizeLimit retorna false para foto de 8 MB', () {
      expect(tLargePhoto.isWithinSizeLimit, isFalse);
    });

    test('isFreshCapture retorna false para foto mayor a 10 minutos', () {
      final oldPhoto = CapturedPhotoEntity(
        localPath: '/tmp/old.jpg',
        fileSizeBytes: 1024,
        capturedAt: DateTime.now().subtract(const Duration(minutes: 15)),
        source: PhotoSource.gallery,
      );

      expect(oldPhoto.isFreshCapture, isFalse);
    });
  });

  group('TakePhotoUseCase', () {
    test('retorna CapturedPhotoEntity al tomar foto con exito', () async {
      when(mockCameraRepository.takePhoto()).thenAnswer(
        (_) async => Right(tPhoto),
      );

      final result = await takePhotoUseCase(NoParams());

      expect(result, Right(tPhoto));
      verify(mockCameraRepository.takePhoto()).called(1);
    });

    test('retorna CameraFailure si el usuario cancela', () async {
      const failure = CameraFailure(message: 'cancelled');
      when(mockCameraRepository.takePhoto()).thenAnswer(
        (_) async => const Left(failure),
      );

      final result = await takePhotoUseCase(NoParams());

      expect(result.isLeft(), isTrue);
    });

    test('retorna PickFromGallery exitosamente', () async {
      when(mockCameraRepository.pickFromGallery()).thenAnswer(
        (_) async => Right(tPhoto),
      );

      final result = await pickGalleryUseCase(NoParams());

      expect(result, Right(tPhoto));
    });
  });

  group('BiometricDataSource', () {
    test('isBiometricAvailable retorna true cuando hay hardware', () async {
      when(mockBiometricDataSource.isBiometricAvailable()).thenAnswer(
        (_) async => true,
      );

      expect(await mockBiometricDataSource.isBiometricAvailable(), isTrue);
    });

    test('isBiometricAvailable retorna false en dispositivo sin sensor',
        () async {
      when(mockBiometricDataSource.isBiometricAvailable()).thenAnswer(
        (_) async => false,
      );

      expect(await mockBiometricDataSource.isBiometricAvailable(), isFalse);
    });

    test('getAvailableBiometrics retorna fingerprint en Android', () async {
      when(mockBiometricDataSource.getAvailableBiometrics()).thenAnswer(
        (_) async => [BiometricType.fingerprint],
      );

      final types = await mockBiometricDataSource.getAvailableBiometrics();

      expect(types, contains(BiometricType.fingerprint));
    });

    test('authenticate retorna true cuando la huella es correcta', () async {
      const reason = 'Verifica tu identidad';
      when(mockBiometricDataSource.authenticate(reason: reason)).thenAnswer(
        (_) async => true,
      );

      final result = await mockBiometricDataSource.authenticate(reason: reason);

      expect(result, isTrue);
    });
  });

  group('Permisos de camara', () {
    test('checkCameraPermission retorna Right(true) cuando esta concedido',
        () async {
      when(mockCameraRepository.checkCameraPermission()).thenAnswer(
        (_) async => const Right(true),
      );

      final result = await mockCameraRepository.checkCameraPermission();

      expect(result, const Right(true));
    });

    test('requestCameraPermission retorna Right(false) si usuario deniega',
        () async {
      when(mockCameraRepository.requestCameraPermission()).thenAnswer(
        (_) async => const Right(false),
      );

      final result = await mockCameraRepository.requestCameraPermission();

      expect(result, const Right(false));
    });
  });
}
