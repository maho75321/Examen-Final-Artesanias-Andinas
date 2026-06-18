import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/favorite_entity.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/favorite_local_datasource.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteLocalDataSource _localDataSource;

  const FavoriteRepositoryImpl({
    required FavoriteLocalDataSource localDataSource,
    required dynamic syncService,
  }) : _localDataSource = localDataSource;

  @override
  Future<Either<Failure, List<FavoriteEntity>>> getFavorites() async {
    try {
      final models = await _localDataSource.getFavorites();

      return Right(
        models
            .map(
              (e) => e.toEntity(),
            )
            .toList(),
      );
    } on DatabaseException catch (e) {
      return Left(
        DatabaseFailure(
          message: e.message,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> addFavorite(
    int productId,
    String productName,
  ) async {
    try {
      await _localDataSource.addFavorite(
        productId,
        productName,
      );

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(
        DatabaseFailure(
          message: e.message,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, void>> removeFavorite(
    int productId,
  ) async {
    try {
      await _localDataSource.removeFavorite(productId);

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(
        DatabaseFailure(
          message: e.message,
        ),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> isFavorite(
    int productId,
  ) async {
    try {
      final result = await _localDataSource.isFavorite(productId);

      return Right(result);
    } on DatabaseException catch (e) {
      return Left(
        DatabaseFailure(
          message: e.message,
        ),
      );
    }
  }
}
