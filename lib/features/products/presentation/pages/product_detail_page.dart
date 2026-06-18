import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../camera/domain/entities/captured_photo_entity.dart';
import '../../../favorites/presentation/controllers/favorite_controller.dart';
import '../../domain/entities/product_entity.dart';
import '../controllers/product_controller.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  final int productId;

  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  CapturedPhotoEntity? _selectedPhoto;

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productDetailProvider(widget.productId));
    final favoritesState = ref.watch(favoritesProvider);

    return Scaffold(
      floatingActionButton: productState.maybeWhen(
        data: (product) => FloatingActionButton.extended(
          onPressed: () => _openTupac(product),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Preguntar a Tupac'),
          backgroundColor: const Color(0xFF8B4513),
        ),
        orElse: () => null,
      ),
      body: productState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (product) {
          final isFavorite =
              favoritesState.valueOrNull?.any((f) => f.productId == product.id) ??
                  false;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    product.name,
                    style: const TextStyle(fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: _buildImage(product.imageUrl),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.add_a_photo),
                    tooltip: 'Anadir foto al producto',
                    onPressed: () => _showPhotoSourceSheet(context),
                  ),
                  IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.white,
                    ),
                    onPressed: () => _toggleFavorite(product, isFavorite),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_selectedPhoto != null) ...[
                        _LocalPhotoBanner(photo: _selectedPhoto!),
                        const SizedBox(height: 16),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            product.formattedPrice,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  color: const Color(0xFF8B4513),
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Chip(
                            label: Text(
                              product.isAvailable
                                  ? 'Disponible'
                                  : 'Sin stock',
                            ),
                            backgroundColor: product.isAvailable
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(label: Text(product.category.name)),
                          if (product.isPremium)
                            const Chip(
                              label: Text('Premium'),
                              backgroundColor: Color(0xFFFFF9C4),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _showPhotoSourceSheet(context),
                          icon: const Icon(Icons.add_a_photo),
                          label: const Text('Anadir foto del producto'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _InfoRow(
                        icon: Icons.person,
                        label: 'Artesano',
                        value: product.artisan,
                      ),
                      _InfoRow(
                        icon: Icons.location_on,
                        label: 'Origen',
                        value: product.origin,
                      ),
                      const Divider(height: 32),
                      Text(
                        'Descripcion',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: product.isAvailable ? () {} : null,
                          icon: const Icon(Icons.shopping_cart),
                          label: Text(
                            product.isAvailable
                                ? 'Agregar al carrito'
                                : 'Sin stock',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildImage(String url) {
    final photo = _selectedPhoto;
    if (photo != null) {
      return Image.file(
        File(photo.localPath),
        fit: BoxFit.cover,
      );
    }

    if (url.isEmpty) {
      return Container(
        color: Colors.brown.shade100,
        child: const Icon(Icons.image, size: 64, color: Colors.brown),
      );
    }

    if (!url.startsWith('http')) {
      final file = File(url);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
        );
      }
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(color: Colors.brown.shade50),
      errorWidget: (_, __, ___) => Container(
        color: Colors.brown.shade100,
        child: const Icon(Icons.broken_image, size: 64),
      ),
    );
  }

  Future<void> _showPhotoSourceSheet(BuildContext context) async {
    final source = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Tomar foto'),
                subtitle: const Text('Abrir la camara del dispositivo'),
                onTap: () => Navigator.of(context).pop('camera'),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Seleccionar de galeria'),
                subtitle: const Text('Elegir una foto existente'),
                onTap: () => Navigator.of(context).pop('gallery'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (source == null || !context.mounted) return;

    final photo = await context.push<CapturedPhotoEntity>(
      '/camera?source=$source',
    );
    if (photo == null || !mounted) return;

    await ref
        .read(productDetailProvider(widget.productId).notifier)
        .updatePhoto(photo.localPath);
    if (!mounted) return;

    setState(() {
      _selectedPhoto = photo;
    });
  }

  void _toggleFavorite(ProductEntity product, bool isFavorite) {
    final controller = ref.read(favoritesProvider.notifier);

    if (isFavorite) {
      controller.removeFavorite(product.id);
    } else {
      controller.addFavorite(product);
    }
  }

  void _openTupac(ProductEntity product) {
    context.push(
      '/chat',
      extra: {
        'productContext': _buildProductContext(product),
        'productName': product.name,
      },
    );
  }

  String _buildProductContext(ProductEntity product) {
    return [
      'Nombre: ${product.name}',
      'Descripcion: ${product.description}',
      'Precio: ${product.formattedPrice}',
      'Categoria: ${product.category.name}',
      'Artesano: ${product.artisan}',
      'Origen: ${product.origin}',
      'Stock: ${product.stock}',
    ].join('\n');
  }
}

class _LocalPhotoBanner extends StatelessWidget {
  final CapturedPhotoEntity photo;

  const _LocalPhotoBanner({required this.photo});

  @override
  Widget build(BuildContext context) {
    final sizeKb = (photo.fileSizeBytes / 1024).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Foto local lista para subir ($sizeKb KB)',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.brown),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
