import 'package:flutter/material.dart';
import 'package:gastos_app/widgets/category_list.dart';
import '../theme/app_colors.dart';
import '../widgets/primary_action_button.dart';
import '../widgets/color_picker_dialog.dart';
import '../widgets/icon_picker_dialog.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/category_model.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  State<ManageCategoriesScreen> createState() =>
      _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  final TextEditingController _nameController = TextEditingController();

  IconData _selectedIcon = Icons.category;
  Color _selectedColor = Colors.blue;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickIcon() async {
    final IconData? icon = await showDialog<IconData>(
      context: context,
      builder: (_) => const IconPickerDialog(),
    );

    if (icon != null) setState(() => _selectedIcon = icon);
  }

  Future<void> _pickColor() async {
    final Color? color = await showDialog<Color>(
      context: context,
      builder: (_) => const ColorPickerDialog(),
    );

    if (color != null) setState(() => _selectedColor = color);
  }

  void _addCategory() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category name is required')),
      );
      return;
    }

    final box = Hive.box<CategoryModel>('categories');
    if (!box.containsKey('other')) {
  await box.put(
    'other',
    CategoryModel(
      id: 'other',
      name: 'Other',
      colorValue: Colors.grey.value,
      iconCodePoint: Icons.receipt_long.codePoint,
    ),
  );
}

    // Check if name or color already exists
    final nameExists =
    box.values.any((category) => category.name.toLowerCase() == name.toLowerCase());
    final colorExists = box.values.any((category) => category.colorValue == _selectedColor.value);

    if (nameExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category name already exists!')),
      );
      return;
    }

    if (colorExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category color already exists!')),
      );
      return;
    }

    // Create category object
    final category = CategoryModel(
      id: const Uuid().v4(), // Unique ID
      name: name,
      colorValue: _selectedColor.value,
      iconCodePoint: _selectedIcon.codePoint,
    );

    // Store in Hive
    await box.put(category.id, category);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Category added successfully!')),
    );

    // Clear input fields
    _nameController.clear();
    setState(() {
      _selectedColor = Colors.blue;
      _selectedIcon = Icons.category;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Manage Categories'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Done',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// CREATE CATEGORY CARD
              Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Create New Category',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),

                    /// CATEGORY NAME
                    const Text(
                      'CATEGORY NAME',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12,
                        letterSpacing: 1,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nameController,
                      style: const TextStyle(fontFamily: 'Manrope'),
                      decoration: InputDecoration(
                        hintText: '',
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    /// ICON + COLOR selectors
                    Row(
                      children: [
                        Expanded(
                          child: _selector(
                            label: 'ICON',
                            onTap: _pickIcon,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppColors.background,
                                  child: Icon(_selectedIcon, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Select',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontFamily: 'Manrope'),
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _selector(
                            label: 'COLOR',
                            onTap: _pickColor,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: _selectedColor,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Selected',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontFamily: 'Manrope'),
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    /// ADD BUTTON
                    PrimaryActionButton(
                      label: 'Add Category',
                      icon: Icons.add,
                      onPressed: _addCategory,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              const CategoryList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _selector({
    required String label,
    required Widget child,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 12,
            letterSpacing: 1,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}
