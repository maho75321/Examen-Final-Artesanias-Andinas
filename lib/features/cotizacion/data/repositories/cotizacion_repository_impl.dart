import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/cotizacion_entity.dart';
import '../../domain/repositories/cotizacion_repository.dart';
import '../datasources/cotizacion_datasource.dart';
import '../models/cotizacion_model.dart';

class CotizacionRepositoryImpl implements CotizacionRepository {
  final CotizacionDataSource dataSource;

  const CotizacionRepositoryImpl({
    required this.dataSource,
  });

  @override
  Future<Either<Failure, CotizacionEntity>> createCotizacion(
    CotizacionEntity cotizacion,
  ) async {
    try {
      final saved = await dataSource.create(
        CotizacionModel.fromEntity(cotizacion),
      );
      return Right(saved);
    } catch (e) {
      return Left(FirestoreHistoryFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCotizacion(String id) async {
    try {
      await dataSource.delete(id);
      return const Right(unit);
    } catch (e) {
      return Left(FirestoreHistoryFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CotizacionEntity>> getCotizacion(String id) async {
    try {
      final cotizacion = await dataSource.getById(id);
      return Right(cotizacion);
    } catch (e) {
      return Left(FirestoreHistoryFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CotizacionEntity>>> getHistorial({
    String? userId,
  }) async {
    try {
      final historial = await dataSource.getHistorial(userId: userId);
      return Right(historial);
    } catch (e) {
      return Left(FirestoreHistoryFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, CotizacionEntity>> updateCotizacion(
    CotizacionEntity cotizacion,
  ) async {
    try {
      final saved = await dataSource.update(
        CotizacionModel.fromEntity(cotizacion),
      );
      return Right(saved);
    } catch (e) {
      return Left(FirestoreHistoryFailure(message: e.toString()));
    }
  }
}
