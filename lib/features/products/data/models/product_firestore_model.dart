import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';

import 'product_model.dart';
import '../../../../core/database/app_database.dart';

extension ProductModelFirestore on ProductModel {

  static ProductModel fromFirestore(
      DocumentSnapshot doc) {
    final data =
        doc.data() as Map<String, dynamic>;

    return ProductModel(
      id: int.tryParse(doc.id) ??
          (data['id'] ?? 0),
      name: data['name'] ?? '',
      description:
          data['description'] ?? '',
      price:
          (data['price'] ?? 0).toDouble(),
      category:
          data['category'] ?? '',
      imageUrl:
          data['imageUrl'] ?? '',
      stock: data['stock'] ?? 0,
      artisan:
          data['artisan'] ?? '',
      origin:
          data['origin'] ?? '',
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'stock': stock,
      'artisan': artisan,
      'origin': origin,
      'updatedAt':
          FieldValue.serverTimestamp(),
    };
  }

  CachedProductsCompanion
      toDriftCompanion() {
    return CachedProductsCompanion.insert(
      id: Value(id),
      name: name,
      description: Value(description),
      price: price,
      category: Value(category),
      imageUrl: Value(imageUrl),
      stock: Value(stock),
      artisan: Value(artisan),
      origin: Value(origin),
      cachedAt:
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}