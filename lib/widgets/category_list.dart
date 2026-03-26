import 'package:flutter/material.dart';
import 'package:gastos_app/models/transaction_model.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category_model.dart';
import '../theme/app_colors.dart';
import '../widgets/color_picker_dialog.dart';
import '../widgets/icon_picker_dialog.dart';

class CategoryList extends StatelessWidget {
  const CategoryList({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<CategoryModel>('categories');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<CategoryModel> box, _) {
        if (box.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: Text(
                'No categories yet!',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        final categories = box.values.toList();

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final category = categories[index];

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: category.color,
                    child: Icon(category.icon, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      category.name,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),

                  /// EDIT BUTTON
                  if(category.id != 'other')
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.yellowAccent),
                    onPressed: () => _showEditDialog(context, category, box),
                  ),

                  /// DELETE BUTTON
                  if(category.id != 'other')
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Delete Category'),
                          content: Text(
                              'Are you sure you want to delete "${category.name}"?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text(
                                'Delete',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm ?? false) {
                        // Get the transactions linked to this category
        final transactionBox = Hive.box<TransactionModel>('transactions');
        final transactionsToUpdate = transactionBox.values.where(
            (tx) => tx.categoryId == category.id).toList();

        // Update all related transactions to point to "Other" category
        for (final tx in transactionsToUpdate) {
          tx.categoryId = 'other';  // Reassign the category ID
          tx.save();  // Save the transaction with the updated categoryId
        }
                        await category.delete();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Category deleted')),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Show popup to edit category
  void _showEditDialog(BuildContext context, CategoryModel category, Box<CategoryModel> box) {
    final nameController = TextEditingController(text: category.name);
    Color selectedColor = category.color;
    IconData selectedIcon = category.icon;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Category'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Name input
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Category Name'),
              ),
              const SizedBox(height: 16),

              /// Icon picker
              Row(
                children: [
                  const Text('Icon:'),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () async {
                      final icon = await showDialog<IconData>(
                        context: context,
                        builder: (_) => const IconPickerDialog(),
                      );
                      if (icon != null) selectedIcon = icon;
                    },
                    child: CircleAvatar(
                      backgroundColor: selectedColor,
                      child: Icon(selectedIcon, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              /// Color picker
              Row(
                children: [
                  const Text('Color:'),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () async {
                      final color = await showDialog<Color>(
                        context: context,
                        builder: (_) => const ColorPickerDialog(),
                      );
                      if (color != null) selectedColor = color;
                    },
                    child: CircleAvatar(
                      backgroundColor: selectedColor,
                      radius: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newName = nameController.text.trim();

              // Uniqueness check
              final nameExists = box.values.any((c) =>
              c.name.toLowerCase() == newName.toLowerCase() &&
                  c.key != category.key);
              final colorExists = box.values.any(
                      (c) => c.colorValue == selectedColor.value && c.key != category.key);

              if (newName.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Name cannot be empty')),
                );
                return;
              }

              if (nameExists) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Name already exists')),
                );
                return;
              }

              if (colorExists) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Color already exists')),
                );
                return;
              }

              // Update category
              category.name = newName;
              category.colorValue = selectedColor.value;
              category.iconCodePoint = selectedIcon.codePoint;
              category.save();

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Category updated')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
