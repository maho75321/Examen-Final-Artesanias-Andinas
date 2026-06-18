import 'package:equatable/equatable.dart';

enum ProductCategory { textiles, ceramica, joyeria, madera, pintura, otro }

class ProductEntity extends Equatable {
  final int id;
  final String name;
  final String description;
  final double price;
  final ProductCategory category;
  final String imageUrl;
  final int stock;
  final String artisan;
  final String origin;

  const ProductEntity({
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

  // Reglas de negocio
  bool get isAvailable => stock > 0;
  bool get isPremium => price > 200;
  String get formattedPrice => 'S/. ${price.toStringAsFixed(2)}';

  ProductEntity copyWith({int? stock}) {
    return ProductEntity(
      id: id,
      name: name,
      description: description,
      price: price,
      category: category,
      imageUrl: imageUrl,
      stock: stock ?? this.stock,
      artisan: artisan,
      origin: origin,
    );
  }

  // 🔥 Clave para el test de igualdad
  @override
  List<Object?> get props => [id, name];
}