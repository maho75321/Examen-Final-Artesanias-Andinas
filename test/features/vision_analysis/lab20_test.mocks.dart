import 'dart:typed_data';

import 'package:artesanias_andinas/core/errors/failures.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/entities/craft_analysis_entity.dart';
import 'package:artesanias_andinas/features/vision_analysis/domain/repositories/image_analysis_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:mockito/mockito.dart';

class MockImageAnalysisRepository extends Mock
    implements ImageAnalysisRepository {
  @override
  Stream<Either<Failure, String>> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  }) {
    return super.noSuchMethod(
      Invocation.method(
        #analyzeImage,
        [],
        {
          #imageBytes: imageBytes,
          #mode: mode,
          #productContext: productContext,
        },
      ),
      returnValue: const Stream<Either<Failure, String>>.empty(),
      returnValueForMissingStub:
          const Stream<Either<Failure, String>>.empty(),
    ) as Stream<Either<Failure, String>>;
  }

  @override
  Stream<Either<Failure, String>> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  }) {
    return super.noSuchMethod(
      Invocation.method(
        #askAboutImage,
        [],
        {
          #imageBytes: imageBytes,
          #question: question,
        },
      ),
      returnValue: const Stream<Either<Failure, String>>.empty(),
      returnValueForMissingStub:
          const Stream<Either<Failure, String>>.empty(),
    ) as Stream<Either<Failure, String>>;
  }

  @override
  Future<Either<Failure, Unit>> saveAnalysis({
    required String userId,
    required CraftAnalysisEntity analysis,
  }) {
    return super.noSuchMethod(
      Invocation.method(
        #saveAnalysis,
        [],
        {
          #userId: userId,
          #analysis: analysis,
        },
      ),
      returnValue: Future<Either<Failure, Unit>>.value(const Right(unit)),
      returnValueForMissingStub:
          Future<Either<Failure, Unit>>.value(const Right(unit)),
    ) as Future<Either<Failure, Unit>>;
  }

  @override
  Future<Either<Failure, List<CraftAnalysisEntity>>> getAnalysisHistory(
    String userId,
  ) {
    return super.noSuchMethod(
      Invocation.method(#getAnalysisHistory, [userId]),
      returnValue:
          Future<Either<Failure, List<CraftAnalysisEntity>>>.value(
        const Right([]),
      ),
      returnValueForMissingStub:
          Future<Either<Failure, List<CraftAnalysisEntity>>>.value(
        const Right([]),
      ),
    ) as Future<Either<Failure, List<CraftAnalysisEntity>>>;
  }
}
