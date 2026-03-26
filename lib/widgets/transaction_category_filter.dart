import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category_model.dart';

typedef CategoryChanged = void Function(CategoryModel? category);

class TransactionCategoryFilter extends StatelessWidget {
  final CategoryModel? selectedCategory;
  final CategoryChanged onChanged;

  const TransactionCategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final categoryBox = Hive.box<CategoryModel>('categories');

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildChip(
            label: 'All',
            selected: selectedCategory == null,
            onTap: () => onChanged(null),
          ),

          for (final category in categoryBox.values)
            _buildChip(
              label: category.name,
              icon: category.icon,
              color: category.color,
              selected: selectedCategory?.id == category.id,
              onTap: () => onChanged(category),
            ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    IconData? icon,
    Color? color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: selected ? Colors.black : color),
              const SizedBox(width: 6),
            ],
            Text(label),
          ],
        ),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
