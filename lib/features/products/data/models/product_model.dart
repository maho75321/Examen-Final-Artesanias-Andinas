import '../../domain/entities/product_entity.dart';

class ProductModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final String category; // String en Data
  final String imageUrl;
  final int stock;
  final String artisan;
  final String origin;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.stock,
    required this.artisan,
    required this.origin,
  });

  // JSON → MODEL (API)
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? json['title'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? 'otro',
      imageUrl: json['image'] ?? json['imageUrl'] ?? '',
      stock: json['stock'] ?? 15,
      artisan: json['artisan'] ?? 'Artesano Andino',
      origin: json['origin'] ?? 'Cusco',
    );
  }

  // MODEL → JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'imageUrl': imageUrl,
        'stock': stock,
        'artisan': artisan,
        'origin': origin,
      };

  // 🔥 OBLIGATORIO (test)
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String? ?? '',
      price: (map['price'] as num).toDouble(),
      category: map['category'] as String? ?? 'otro',
      imageUrl: map['imageUrl'] as String? ?? '',
      stock: map['stock'] as int? ?? 0,
      artisan: map['artisan'] as String? ?? '',
      origin: map['origin'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => toJson();

  // MODEL → ENTITY (String → enum)
  ProductEntity toEntity() {
    return ProductEntity(
      id: id,
      name: name,
      description: description,
      price: price,
      category: _mapCategory(category),
      imageUrl: imageUrl,
      stock: stock,
      artisan: artisan,
      origin: origin,
    );
  }

  // ENTITY → MODEL
  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      price: entity.price,
      category: entity.category.name,
      imageUrl: entity.imageUrl,
      stock: entity.stock,
      artisan: entity.artisan,
      origin: entity.origin,
    );
  }

  // 🔥 Mapeo requerido por test (incluye "jewelery")
  static ProductCategory _mapCategory(String category) {
    switch (category.toLowerCase()) {
      case 'textiles':
        return ProductCategory.textiles;
      case 'ceramica':
      case 'cerámica':
        return ProductCategory.ceramica;
      case 'joyeria':
      case 'jewelery':
        return ProductCategory.joyeria;
      case 'madera':
        return ProductCategory.madera;
      case 'pintura':
        return ProductCategory.pintura;
      default:
        return ProductCategory.otro;
    }
  }
}