import 'dart:typed_data';

import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/entities/craft_analysis_entity.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/usecases/analyze_image_usecase.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/usecases/ask_about_image_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'lab20_test.mocks.dart';

void main() {
  late MockImageAnalysisRepository mockRepository;
  late AnalyzeImageUseCase analyzeUseCase;
  late AskAboutImageUseCase askUseCase;

  final fakeImageBytes = Uint8List(100);
  final tAnalysis = CraftAnalysisEntity(
    id: 'ana-001',
    imagePath: '/tmp/artesania.jpg',
    analysisText: 'Textil andino con tecnica Chinchero.',
    mode: AnalysisMode.quick,
    analyzedAt: DateTime(2026, 5, 23),
  );

  setUp(() {
    mockRepository = MockImageAnalysisRepository();
    analyzeUseCase = AnalyzeImageUseCase(mockRepository);
    askUseCase = AskAboutImageUseCase(mockRepository);
  });

  group('CraftAnalysisEntity - reglas de negocio', () {
    test('isComplete retorna true cuando tiene texto y no esta streaming', () {
      expect(tAnalysis.isComplete, isTrue);
    });

    test('isComplete retorna false durante streaming', () {
      final streaming = CraftAnalysisEntity(
        id: 's1',
        imagePath: '/tmp/a.jpg',
        analysisText: 'Textil...',
        mode: AnalysisMode.quick,
        analyzedAt: DateTime.now(),
        isStreaming: true,
      );

      expect(streaming.isComplete, isFalse);
    });

    test('hasImage retorna false cuando imagePath esta vacio', () {
      final noImage = CraftAnalysisEntity(
        id: 'n1',
        imagePath: '',
        analysisText: '',
        mode: AnalysisMode.quick,
        analyzedAt: DateTime.now(),
      );

      expect(noImage.hasImage, isFalse);
    });

    test('isQuick retorna true para modo quick', () {
      expect(tAnalysis.isQuick, isTrue);
    });

    test('copyWith actualiza texto manteniendo el modo', () {
      final updated = tAnalysis.copyWith(analysisText: 'Nuevo texto');

      expect(updated.analysisText, 'Nuevo texto');
      expect(updated.mode, AnalysisMode.quick);
    });
  });

  group('AnalyzeImageUseCase - analisis con modo predefinido', () {
    test('emite tokens al analizar en modo quick', () async {
      final tokens = ['Textil ', 'andino ', 'de Chinchero.'];
      when(
        mockRepository.analyzeImage(
          imageBytes: fakeImageBytes,
          mode: AnalysisMode.quick,
        ),
      ).thenAnswer(
        (_) => Stream.fromIterable(
          tokens.map<Either<Failure, String>>((token) => Right(token)),
        ),
      );

      final result = analyzeUseCase(
        AnalyzeImageParams(
          imageBytes: fakeImageBytes,
          mode: AnalysisMode.quick,
        ),
      );
      final chunks = await result.toList();

      expect(chunks.length, 3);
      expect(chunks.first.getOrElse(() => ''), 'Textil ');
    });

    test('emite Left(VisionAnalysisFailure) si Gemini falla', () async {
      const failure = VisionAnalysisFailure(message: 'API error');
      when(
        mockRepository.analyzeImage(
          imageBytes: fakeImageBytes,
          mode: AnalysisMode.detailed,
        ),
      ).thenAnswer((_) => Stream.value(const Left(failure)));

      final result = analyzeUseCase(
        AnalyzeImageParams(
          imageBytes: fakeImageBytes,
          mode: AnalysisMode.detailed,
        ),
      );
      final chunks = await result.toList();

      expect(chunks.first.isLeft(), isTrue);
    });
  });

  group('AskAboutImageUseCase - pregunta libre', () {
    test('emite tokens al responder pregunta libre', () async {
      const question = 'Cuanto cuesta esta pieza?';
      when(
        mockRepository.askAboutImage(
          imageBytes: fakeImageBytes,
          question: question,
        ),
      ).thenAnswer(
        (_) => Stream.fromIterable(
          const [
            Right<Failure, String>('Su precio '),
            Right<Failure, String>('estimado es '),
            Right<Failure, String>('40-60 USD.'),
          ],
        ),
      );

      final result = askUseCase(
        AskAboutImageParams(
          imageBytes: fakeImageBytes,
          question: question,
        ),
      );
      final chunks = await result.toList();

      expect(chunks.length, 3);
    });

    test('retorna failure si la imagen es invalida', () async {
      const failure = VisionAnalysisFailure(message: 'Invalid image');
      final emptyBytes = Uint8List(0);
      when(
        mockRepository.askAboutImage(
          imageBytes: emptyBytes,
          question: 'test',
        ),
      ).thenAnswer((_) => Stream.value(const Left(failure)));

      final result = askUseCase(
        AskAboutImageParams(
          imageBytes: emptyBytes,
          question: 'test',
        ),
      );

      expect((await result.first).isLeft(), isTrue);
    });
  });

  group('Historial - getAnalysisHistory y saveAnalysis', () {
    test('retorna lista de analisis del historial', () async {
      when(mockRepository.getAnalysisHistory('uid-123')).thenAnswer(
        (_) async => Right([tAnalysis]),
      );

      final result = await mockRepository.getAnalysisHistory('uid-123');

      expect(result.getOrElse(() => []).length, 1);
    });

    test('saveAnalysis retorna Right(unit) en exito', () async {
      when(
        mockRepository.saveAnalysis(
          userId: 'uid-1',
          analysis: tAnalysis,
        ),
      ).thenAnswer((_) async => const Right(unit));

      final result = await mockRepository.saveAnalysis(
        userId: 'uid-1',
        analysis: tAnalysis,
      );

      expect(result.isRight(), isTrue);
    });

    test('getAnalysisHistory retorna failure cuando Firestore falla', () async {
      const failure = VisionAnalysisFailure(message: 'Permission denied');
      when(mockRepository.getAnalysisHistory('uid-error')).thenAnswer(
        (_) async => const Left(failure),
      );

      final result = await mockRepository.getAnalysisHistory('uid-error');

      expect(result.isLeft(), isTrue);
    });
  });
}
