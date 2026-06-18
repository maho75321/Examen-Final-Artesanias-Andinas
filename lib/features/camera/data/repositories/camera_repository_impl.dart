import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/captured_photo_entity.dart';
import '../../domain/repositories/camera_repository.dart';
import '../datasources/camera_datasource.dart';

class CameraRepositoryImpl implements CameraRepository {
  final CameraDataSource dataSource;

  const CameraRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, CapturedPhotoEntity>> takePhoto() async {
    try {
      final model = await dataSource.takePhoto();
      return Right(model);
    } on CameraException catch (e) {
      return Left(CameraFailure(message: '${e.code}: ${e.message}'));
    } catch (e) {
      return Left(CameraFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CapturedPhotoEntity>> pickFromGallery() async {
    try {
      final model = await dataSource.pickFromGallery();
      return Right(model);
    } on CameraException catch (e) {
      return Left(CameraFailure(message: '${e.code}: ${e.message}'));
    } catch (e) {
      return Left(CameraFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> checkCameraPermission() async {
    try {
      final granted = await dataSource.checkPermission();
      return Right(granted);
    } catch (e) {
      return Left(CameraFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> requestCameraPermission() async {
    try {
      final granted = await dataSource.requestPermission();
      return Right(granted);
    } catch (e) {
      return Left(CameraFailure(message: e.toString()));
    }
  }
}
