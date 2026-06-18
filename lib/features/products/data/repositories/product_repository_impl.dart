import 'dart:async';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/sync/sync_service.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_datasource.dart';
import '../models/product_model.dart';
import 'product_repository_mock.dart';

class ProductRepositoryImpl
    implements ProductRepository {

  final ProductLocalDataSource
      _localDataSource;

  final SyncService
      _syncService;

  const ProductRepositoryImpl({
    required ProductLocalDataSource
        localDataSource,
    required SyncService
        syncService,
  })  : _localDataSource =
            localDataSource,
        _syncService =
            syncService;

  @override
  Future<Either<Failure,
      List<ProductEntity>>>
      getProducts() async {

    try {
      final cached =
          await _localDataSource
              .getCachedProducts();

      if (cached.isEmpty) {
        await _localDataSource.cacheProducts(ProductRepositoryMock.mockModels);
        return Right(ProductRepositoryMock.mockEntities);
      }

      unawaited(
        _syncService
            .syncProductsFromCloud(),
      );

      return Right(
        cached
            .map((e) =>
                e.toEntity())
            .toList(),
      );
    } on CacheException catch (e) {
      return Left(
        DatabaseFailure(
            message:
                e.message),
      );
    }
  }

  @override
  Future<Either<Failure,
      ProductEntity>>
      getProductById(
    int id,
  ) async {

    final cached =
        await _localDataSource
            .getCachedProducts();

    final all = cached.isEmpty
        ? ProductRepositoryMock.mockModels
        : cached;

    final product =
        all.firstWhere(
      (e) => e.id == id,
      orElse: () =>
          throw const CacheException(
        message:
            'No encontrado',
      ),
    );

    return Right(
        product.toEntity());
  }

  @override
  Future<Either<Failure,
      List<ProductEntity>>>
      searchProducts(
          String query) async {

    final cached =
        await _localDataSource
            .getCachedProducts();

    final all = cached.isEmpty
        ? ProductRepositoryMock.mockModels
        : cached;

    return Right(
      all
          .where((e) =>
              e.name
                  .toLowerCase()
                  .contains(query
                      .toLowerCase()))
          .map((e) =>
              e.toEntity())
          .toList(),
    );
  }

  @override
  Future<Either<Failure,
      List<ProductEntity>>>
      getProductsByCategory(
    ProductCategory
        category,
  ) async {

    final cached =
        await _localDataSource
            .getCachedProducts();

    final all = cached.isEmpty
        ? ProductRepositoryMock.mockModels
        : cached;

    return Right(
      all
          .map((e) =>
              e.toEntity())
          .where((e) =>
              e.category ==
              category)
          .toList(),
    );
  }

  @override
  Future<Either<Failure,
      void>>
      cacheProducts(
    List<ProductEntity>
        products,
  ) async {

    await _localDataSource
        .cacheProducts(
      products
          .map(ProductModel
              .fromEntity)
          .toList(),
    );

    return const Right(
        null);
  }

  @override
  Future<Either<Failure, void>> updateProductImage(
    int productId,
    String imagePath,
  ) async {
    try {
      final cached = await _localDataSource.getCachedProducts();
      if (cached.isEmpty) {
        await _localDataSource.cacheProducts(ProductRepositoryMock.mockModels);
      }

      await _localDataSource.updateProductImage(productId, imagePath);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(DatabaseFailure(message: e.message));
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }
}

void unawaited(
    Future future) {}
