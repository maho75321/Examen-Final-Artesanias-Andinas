import 'package:drift/drift.dart';

class CachedProducts extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  RealColumn get price => real()();
  TextColumn get category => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  TextColumn get artisan => text().nullable()();
  TextColumn get origin => text().nullable()();
  IntColumn get cachedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class Favorites extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().unique()();
  TextColumn get productName => text()();
  IntColumn get addedAt => integer()();
}

class CachedUsers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get role =>
      text().withDefault(const Constant('customer'))();
  TextColumn get token => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text()();
  TextColumn get actionType => text()();
  TextColumn get payload => text()();
  IntColumn get retryCount =>
      integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
}