import 'dart:io';
import 'dart:typed_data';

import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/core/permissions/permission_service.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:artesanias_andinas/features/ai_chat/domain/usecases/send_message_usecase.dart';
import 'package:artesanias_andinas/features/auth/data/datasources/biometric_datasource.dart';
import 'package:artesanias_andinas/features/auth/domain/usecases/authenticate_biometric_usecase.dart';
import 'package:artesanias_andinas/features/camera/domain/entities/captured_photo_entity.dart';
import 'package:artesanias_andinas/features/camera/domain/repositories/camera_repository.dart';
import 'package:artesanias_andinas/features/camera/domain/usecases/pick_from_gallery_usecase.dart';
import 'package:artesanias_andinas/features/camera/domain/usecases/take_photo_usecase.dart';
import 'package:artesanias_andinas/features/cotizacion/domain/entities/cotizacion_entity.dart';
import 'package:artesanias_andinas/features/cotizacion/domain/repositories/cotizacion_repository.dart';
import 'package:artesanias_andinas/features/cotizacion/presentation/controllers/cotizacion_controller.dart';
import 'package:artesanias_andinas/features/location/domain/entities/location_entity.dart';
import 'package:artesanias_andinas/features/location/domain/repositories/location_repository.dart';
import 'package:artesanias_andinas/features/location/domain/usecases/get_current_location_usecase.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/entities/craft_analysis_entity.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/repositories/image_analysis_repository.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/usecases/analyze_image_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';

void main() {
  test('CotizacionParser extrae datos clave del analisis markdown', () {
    final parsed = CotizacionParser.parse('''
## Tipo de Artesania
- Clasificacion: textil
## Tecnica Utilizada
- Técnica: tejido en telar
## Origen Regional
- Origen: Cusco
## Materiales
- Materiales: lana de alpaca
## Cotizacion
- Precio estimado USD: 40-60
- Precio estimado PEN: 150-220
''');

    expect(parsed.tipo, TipoArtesania.textil);
    expect(parsed.tecnica, 'tejido en telar');
    expect(parsed.origen, 'Cusco');
    expect(parsed.material, 'lana de alpaca');
    expect(parsed.precioUsd, 50);
    expect(parsed.precioSoles, 185);
  });

  test('CotizacionNotifier analiza imagen, captura GPS y guarda Firestore', () async {
    final tempDir = await Directory.systemTemp.createTemp('cotizacion_test');
    final image = File('${tempDir.path}/pieza.jpg');
    await image.writeAsBytes([1, 2, 3, 4]);

    final repository = _FakeCotizacionRepository();
    final notifier = CotizacionNotifier(
      authenticate: AuthenticateBiometricUseCase(
        dataSource: _FakeBiometricDataSource(),
      ),
      analyzeImage: AnalyzeImageUseCase(_FakeImageAnalysisRepository()),
      getLocation: GetCurrentLocationUseCase(
        repository: _FakeLocationRepository(),
      ),
      sendMessage: SendMessageStreamingUseCase(_FakeAiChatRepository()),
      takePhoto: TakePhotoUseCase(
        repository: _FakeCameraRepository(image.path),
      ),
      pickGallery: PickFromGalleryUseCase(
        repository: _FakeCameraRepository(image.path),
      ),
      repository: repository,
    );

    await notifier.analizarFoto(image.path);
    await notifier.guardarCotizacion('user-1');

    expect(notifier.state.isAuthenticated, isTrue);
    expect(notifier.state.cotizacion, isNotNull);
    expect(notifier.state.cotizacion!.tipo, TipoArtesania.textil);
    expect(notifier.state.cotizacion!.tieneUbicacion, isTrue);
    expect(repository.saved, hasLength(1));

    await tempDir.delete(recursive: true);
  });
}

class _FakeBiometricDataSource implements BiometricDataSource {
  @override
  Future<bool> authenticate({required String reason}) async => true;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => const [];

  @override
  Future<bool> isBiometricAvailable() async => true;
}

class _FakeImageAnalysisRepository implements ImageAnalysisRepository {
  @override
  Stream<Either<Failure, String>> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  }) async* {
    yield const Right('Tipo: textil\n');
    yield const Right('Técnica: tejido en telar\n');
    yield const Right('Origen: Cusco\n');
    yield const Right('Materiales: lana de alpaca\n');
    yield const Right('Precio USD: 40-60\n');
    yield const Right('Precio PEN: 150-220\n');
  }

  @override
  Stream<Either<Failure, String>> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  }) async* {}

  @override
  Future<Either<Failure, List<CraftAnalysisEntity>>> getAnalysisHistory(
    String userId,
  ) async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, Unit>> saveAnalysis({
    required String userId,
    required CraftAnalysisEntity analysis,
  }) async {
    return const Right(unit);
  }
}

class _FakeLocationRepository implements LocationRepository {
  final location = LocationEntity(
    latitude: -13.5319,
    longitude: -71.9675,
    accuracy: 12,
    timestamp: DateTime(2026, 6, 16),
  );

  @override
  Future<Either<Failure, LocationEntity>> getCurrentLocation() async {
    return Right(location);
  }

  @override
  Future<Either<Failure, bool>> checkLocationPermission() async {
    return const Right(true);
  }

  @override
  Future<Either<Failure, AppPermissionStatus>>
      checkLocationPermissionStatus() async {
    return const Right(AppPermissionStatus.granted);
  }

  @override
  Future<Either<Failure, bool>> openLocationSettings() async {
    return const Right(true);
  }

  @override
  Future<Either<Failure, bool>> requestLocationPermission() async {
    return const Right(true);
  }

  @override
  Future<Either<Failure, AppPermissionStatus>>
      requestLocationPermissionStatus() async {
    return const Right(AppPermissionStatus.granted);
  }

  @override
  Stream<Either<Failure, LocationEntity>> watchLocation() async* {
    yield Right(location);
  }
}

class _FakeAiChatRepository implements AiChatRepository {
  @override
  int get sessionTokenCount => 8;

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> getChatHistory(
    String userId,
  ) async {
    return const Right([]);
  }

  @override
  void resetSession() {}

  @override
  Future<Either<Failure, ChatMessageEntity>> sendMessage({
    required String message,
    String? productContext,
  }) async {
    return Right(
      ChatMessageEntity(
        id: 'chat-1',
        text: 'Respuesta de Tupac',
        role: MessageRole.model,
        timestamp: DateTime(2026, 6, 16),
      ),
    );
  }

  @override
  Stream<Either<Failure, String>> sendMessageStreaming({
    required String message,
    String? productContext,
  }) async* {
    yield const Right('Respuesta de Tupac');
  }

  @override
  Future<Either<Failure, Unit>> saveMessage({
    required String userId,
    required ChatMessageEntity message,
  }) async {
    return const Right(unit);
  }
}

class _FakeCameraRepository implements CameraRepository {
  final String imagePath;

  const _FakeCameraRepository(this.imagePath);

  @override
  Future<Either<Failure, bool>> checkCameraPermission() async {
    return const Right(true);
  }

  @override
  Future<Either<Failure, CapturedPhotoEntity>> pickFromGallery() async {
    return Right(_photo(PhotoSource.gallery));
  }

  @override
  Future<Either<Failure, bool>> requestCameraPermission() async {
    return const Right(true);
  }

  @override
  Future<Either<Failure, CapturedPhotoEntity>> takePhoto() async {
    return Right(_photo(PhotoSource.camera));
  }

  CapturedPhotoEntity _photo(PhotoSource source) {
    return CapturedPhotoEntity(
      localPath: imagePath,
      fileSizeBytes: 4,
      capturedAt: DateTime(2026, 6, 16),
      source: source,
    );
  }
}

class _FakeCotizacionRepository implements CotizacionRepository {
  final List<CotizacionEntity> saved = [];

  @override
  Future<Either<Failure, CotizacionEntity>> createCotizacion(
    CotizacionEntity cotizacion,
  ) async {
    saved.add(cotizacion);
    return Right(cotizacion);
  }

  @override
  Future<Either<Failure, Unit>> deleteCotizacion(String id) async {
    saved.removeWhere((item) => item.id == id);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, CotizacionEntity>> getCotizacion(String id) async {
    return Right(saved.firstWhere((item) => item.id == id));
  }

  @override
  Future<Either<Failure, List<CotizacionEntity>>> getHistorial({
    String? userId,
  }) async {
    return Right(saved);
  }

  @override
  Future<Either<Failure, CotizacionEntity>> updateCotizacion(
    CotizacionEntity cotizacion,
  ) async {
    return Right(cotizacion);
  }
}
