import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/craft_analysis_entity.dart';
import '../../domain/repositories/image_analysis_repository.dart';
import '../datasources/vision_datasource.dart';
import '../models/craft_analysis_model.dart';

class ImageAnalysisRepositoryImpl implements ImageAnalysisRepository {
  final VisionDataSource vision;
  final FirebaseFirestore firestore;

  const ImageAnalysisRepositoryImpl({
    required this.vision,
    required this.firestore,
  });

  @override
  Stream<Either<Failure, String>> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  }) async* {
    try {
      final stream = vision.analyzeImage(
        imageBytes: imageBytes,
        mode: mode,
        productContext: productContext,
      );

      await for (final chunk in stream) {
        yield Right(chunk);
      }
    } catch (e) {
      yield Left(VisionAnalysisFailure(message: e.toString()));
    }
  }

  @override
  Stream<Either<Failure, String>> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  }) async* {
    try {
      final stream = vision.askAboutImage(
        imageBytes: imageBytes,
        question: question,
      );

      await for (final chunk in stream) {
        yield Right(chunk);
      }
    } catch (e) {
      yield Left(VisionAnalysisFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveAnalysis({
    required String userId,
    required CraftAnalysisEntity analysis,
  }) async {
    try {
      final model = CraftAnalysisModel.fromEntity(analysis);
      await firestore
          .collection('users')
          .doc(userId)
          .collection('vision_history')
          .doc(analysis.id)
          .set(model.toFirestore());

      return const Right(unit);
    } catch (e) {
      return Left(VisionAnalysisFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CraftAnalysisEntity>>> getAnalysisHistory(
    String userId,
  ) async {
    try {
      final snap = await firestore
          .collection('users')
          .doc(userId)
          .collection('vision_history')
          .orderBy('analyzedAt', descending: true)
          .limit(20)
          .get();

      return Right(snap.docs.map(CraftAnalysisModel.fromFirestore).toList());
    } catch (e) {
      return Left(VisionAnalysisFailure(message: e.toString()));
    }
  }
}
