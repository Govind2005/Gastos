import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category_model.dart';
import '../theme/app_colors.dart';

class ColorPickerDialog extends StatelessWidget {
  const ColorPickerDialog({super.key});

  static const List<Color> colors = [
    // Reds
    Color(0xFFE53935),
    Color(0xFFD32F2F),
    Color(0xFFC62828),
    Color(0xFFB71C1C),

    // Pinks
    Color(0xFFE91E63),
    Color(0xFFD81B60),
    Color(0xFFC2185B),
    Color(0xFFAD1457),

    // Purples
    Color(0xFF9C27B0),
    Color(0xFF8E24AA),
    Color(0xFF7B1FA2),
    Color(0xFF6A1B9A),

    // Deep Purple
    Color(0xFF673AB7),
    Color(0xFF5E35B1),
    Color(0xFF512DA8),
    Color(0xFF4527A0),

    // Indigo
    Color(0xFF3F51B5),
    Color(0xFF3949AB),
    Color(0xFF303F9F),
    Color(0xFF283593),

    // Blue
    Color(0xFF2196F3),
    Color(0xFF1E88E5),
    Color(0xFF1976D2),
    Color(0xFF1565C0),

    // Light Blue
    Color(0xFF03A9F4),
    Color(0xFF039BE5),
    Color(0xFF0288D1),
    Color(0xFF0277BD),

    // Cyan
    Color(0xFF00BCD4),
    Color(0xFF00ACC1),
    Color(0xFF0097A7),
    Color(0xFF00838F),

    // Teal
    Color(0xFF009688),
    Color(0xFF00897B),
    Color(0xFF00796B),
    Color(0xFF00695C),

    // Green
    Color(0xFF4CAF50),
    Color(0xFF43A047),
    Color(0xFF388E3C),
    Color(0xFF2E7D32),

    // Light Green
    Color(0xFF8BC34A),
    Color(0xFF7CB342),
    Color(0xFF689F38),
    Color(0xFF558B2F),

    // Lime
    Color(0xFFCDDC39),
    Color(0xFFC0CA33),
    Color(0xFFA4B42B),
    Color(0xFF9E9D24),

    // Yellow
    Color(0xFFFFEB3B),
    Color(0xFFFDD835),
    Color(0xFFFBC02D),
    Color(0xFFF9A825),

    // Amber
    Color(0xFFFFC107),
    Color(0xFFFFB300),
    Color(0xFFFFA000),
    Color(0xFFFF8F00),

    // Orange
    Color(0xFFFF9800),
    Color(0xFFFB8C00),
    Color(0xFFF57C00),
    Color(0xFFEF6C00),

    // Deep Orange
    Color(0xFFFF5722),
    Color(0xFFF4511E),
    Color(0xFFE64A19),
    Color(0xFFD84315),

    // Browns / Greys
    Color(0xFF795548),
    Color(0xFF6D4C41),
    Color(0xFF5D4037),
    Color(0xFF455A64),
  ];

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.6;

    /// 🔑 Get used colors from Hive
    final categoryBox = Hive.box<CategoryModel>('categories');
    final usedColors =
    categoryBox.values.map((c) => c.colorValue).toSet();

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Color',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),

            /// ✅ SCROLLABLE GRID
            SizedBox(
              height: maxHeight,
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: colors.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final color = colors[index];
                  final isUsed = usedColors.contains(color.value);

                  return GestureDetector(
                    onTap: isUsed
                        ? null
                        : () => Navigator.pop(context, color),
                    child: CircleAvatar(
                      backgroundColor:
                      isUsed ? color.withOpacity(0.35) : color,
                      child: isUsed
                          ? const Icon(
                        Icons.lock,
                        size: 16,
                        color: Colors.white70,
                      )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
