import 'package:flutter/material.dart';
import '../../domain/entities/product_entity.dart';

class CategoryFilterBar extends StatelessWidget {
  final ProductCategory selected;
  final Function(ProductCategory) onSelected;

  const CategoryFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    const categories = ProductCategory.values;

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selected;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: ChoiceChip(
              label: Text(category.name.toUpperCase()),
              selected: isSelected,
              onSelected: (_) => onSelected(category),
            ),
          );
        },
      ),
    );
  }
}
