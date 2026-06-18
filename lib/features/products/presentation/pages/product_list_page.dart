import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/product_entity.dart';
import '../controllers/product_controller.dart';
import '../widgets/product_card.dart';
import '../widgets/category_filter_bar.dart';

class ProductListPage extends ConsumerStatefulWidget {
  const ProductListPage({super.key});

  @override
  ConsumerState<ProductListPage> createState() =>
      _ProductListPageState();
}

class _ProductListPageState extends ConsumerState<ProductListPage> {
  ProductCategory selectedCategory = ProductCategory.textiles;

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Artesanias Andinas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.request_quote),
            tooltip: 'Cotizar artesania',
            onPressed: () => context.push('/cotizacion'),
          ),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Asistente IA Tupac',
            onPressed: () => context.push('/chat'),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () => context.go('/favorites'),
          ),
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () => context.push('/artisans'),
          ),
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: 'Ver artesanos cercanos',
            onPressed: () => context.push('/location'),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearch(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔥 FILTRO (SIN DEPENDER DE CONTROLLER)
          CategoryFilterBar(
            selected: selectedCategory,
            onSelected: (category) {
              setState(() {
                selectedCategory = category;
              });
            },
          ),

          Expanded(
            child: productsState.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off, size: 64),
                    const SizedBox(height: 16),
                    Text('Error: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref
                          .read(productListProvider.notifier)
                          .refresh(),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
              data: (products) {
                // 🔥 FILTRO LOCAL (SOLUCIÓN SIN ERRORES)
                final filtered = products
                    .where((p) => p.category == selectedCategory)
                    .toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('No hay productos en esta categoría'),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => ProductCard(
                    product: filtered[i],
                    onTap: () => context.go(
                      '/products/${filtered[i].id}',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: _ProductSearchDelegate(ref),
    );
  }
}

class _ProductSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;

  _ProductSearchDelegate(this.ref);

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () => query = '',
        ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, ''),
      );

  @override
  Widget buildResults(BuildContext context) {
    ref.read(searchResultsProvider.notifier).search(query);
    final results = ref.watch(searchResultsProvider);

    return results.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (products) => ListView.builder(
        itemCount: products.length,
        itemBuilder: (_, i) => ListTile(
          title: Text(products[i].name),
          subtitle: Text(products[i].formattedPrice),
          onTap: () {
            close(context, '');
            context.go('/products/${products[i].id}');
          },
        ),
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) =>
      buildResults(context);
}
