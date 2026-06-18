import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/favorite_model.dart';

abstract class FavoriteLocalDataSource {
  Future<List<FavoriteModel>> getFavorites();
  Future<void> addFavorite(
    int productId,
    String productName,
  );
  Future<void> removeFavorite(int productId);
  Future<bool> isFavorite(int productId);
}

class FavoriteLocalDataSourceImpl implements FavoriteLocalDataSource {
  final AppDatabase database;

  const FavoriteLocalDataSourceImpl({
    required this.database,
  });

  @override
  Future<List<FavoriteModel>> getFavorites() async {
    try {
      final rows = await database
          .select(
            database.favorites,
          )
          .get();

      return rows
          .map(
            (e) => FavoriteModel(
              id: e.id,
              productId: e.productId,
              productName: e.productName,
              addedAt: e.addedAt,
            ),
          )
          .toList();
    } catch (e) {
      throw DatabaseException(
        message: e.toString(),
      );
    }
  }

  @override
  Future<void> addFavorite(
    int productId,
    String productName,
  ) async {
    await database
        .into(
          database.favorites,
        )
        .insert(
          FavoritesCompanion.insert(
            productId: productId,
            productName: productName,
            addedAt: DateTime.now().millisecondsSinceEpoch,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  @override
  Future<void> removeFavorite(
    int productId,
  ) async {
    await (database.delete(database.favorites)
          ..where((tbl) => tbl.productId.equals(productId)))
        .go();
  }

  @override
  Future<bool> isFavorite(
    int productId,
  ) async {
    final result = await (database.select(database.favorites)
          ..where((t) => t.productId.equals(productId)))
        .get();

    return result.isNotEmpty;
  }
}
