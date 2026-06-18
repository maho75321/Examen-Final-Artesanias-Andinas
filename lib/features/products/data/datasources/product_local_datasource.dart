import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/product_model.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>>
      getCachedProducts();

  Future<void> cacheProducts(
      List<ProductModel>
          products);

  Future<void> updateProductImage(
    int productId,
    String imagePath,
  );
}

class ProductLocalDataSourceImpl
    implements
        ProductLocalDataSource {

  final AppDatabase
      database;

  const ProductLocalDataSourceImpl({
    required this.database,
  });

  @override
  Future<List<ProductModel>>
      getCachedProducts()
          async {

    try {
      final rows =
          await database
              .select(database
                  .cachedProducts)
              .get();

      return rows
          .map(
            (e) => ProductModel(
              id: e.id,
              name: e.name,
              description:
                  e.description ??
                      '',
              price: e.price,
              category:
                  e.category ??
                      '',
              imageUrl:
                  e.imageUrl ??
                      '',
              stock:
                  e.stock,
              artisan:
                  e.artisan ??
                      '',
              origin:
                  e.origin ??
                      '',
            ),
          )
          .toList();
    } catch (e) {
      throw CacheException(
        message:
            e.toString(),
      );
    }
  }

  @override
  Future<void>
      cacheProducts(
    List<ProductModel>
        products,
  ) async {

    await database.batch(
        (batch) {

      batch.deleteAll(
          database
              .cachedProducts);

      for (final p
          in products) {

        batch.insert(
          database
              .cachedProducts,
          CachedProductsCompanion
              .insert(
            id:
                Value(p.id),
            name:
                p.name,
            description:
                Value(
                    p.description),
            price:
                p.price,
            category:
                Value(
                    p.category),
            imageUrl:
                Value(
                    p.imageUrl),
            stock:
                Value(
                    p.stock),
            artisan:
                Value(
                    p.artisan),
            origin:
                Value(
                    p.origin),
            cachedAt:
                DateTime.now()
                    .millisecondsSinceEpoch,
          ),
        );
      }
    });
  }

  @override
  Future<void> updateProductImage(
    int productId,
    String imagePath,
  ) async {
    await (database.update(database.cachedProducts)
          ..where((table) => table.id.equals(productId)))
        .write(
      CachedProductsCompanion(
        imageUrl: Value(imagePath),
        cachedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }
}
