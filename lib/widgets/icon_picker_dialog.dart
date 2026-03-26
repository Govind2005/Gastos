import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category_model.dart';
import '../theme/app_colors.dart';

class IconPickerDialog extends StatelessWidget {
  const IconPickerDialog({super.key});

  static const List<IconData> icons = [
    // Shopping / Food
    Icons.shopping_cart,
    Icons.shopping_bag,
    Icons.store,
    Icons.local_mall,
    Icons.fastfood,
    Icons.restaurant,
    Icons.coffee,
    Icons.local_pizza,
    Icons.icecream,
    Icons.cake,

    // Home / Utilities
    Icons.home,
    Icons.house,
    Icons.chair,
    Icons.bed,
    Icons.lightbulb,
    Icons.water_drop,
    Icons.electric_bolt,
    Icons.local_gas_station,
    Icons.wifi,
    Icons.tv,

    // Transport / Travel
    Icons.directions_car,
    Icons.local_taxi,
    Icons.directions_bus,
    Icons.train,
    Icons.subway,
    Icons.flight,
    Icons.two_wheeler,
    Icons.directions_bike,
    Icons.map,
    Icons.navigation,

    // Health / Fitness
    Icons.health_and_safety,
    Icons.local_hospital,
    Icons.medical_services,
    Icons.medication,
    Icons.fitness_center,
    Icons.spa,
    Icons.self_improvement,

    // Entertainment
    Icons.movie,
    Icons.music_note,
    Icons.headphones,
    Icons.videogame_asset,
    Icons.sports_esports,
    Icons.sports_soccer,
    Icons.sports_cricket,
    Icons.theaters,
    Icons.tv_off,

    // Finance / Bills
    Icons.account_balance,
    Icons.account_balance_wallet,
    Icons.wallet,
    Icons.credit_card,
    Icons.payments,
    Icons.receipt,
    Icons.receipt_long,
    Icons.subscriptions,
    Icons.attach_money,
    Icons.money_off,

    // Lifestyle / Personal
    Icons.favorite,
    Icons.pets,
    Icons.child_care,
    Icons.face,
    Icons.brush,
    Icons.watch,
    Icons.checkroom,
    Icons.shopping_cart_checkout,

    // Work / Education
    Icons.work,
    Icons.business,
    Icons.school,
    Icons.menu_book,
    Icons.laptop,
    Icons.computer,
    Icons.print,
    Icons.badge,

    // Misc / Catch-all
    Icons.category,
    Icons.star,
    Icons.label,
    Icons.bookmark,
    Icons.flag,
    Icons.light_mode,
    Icons.nightlight,
  ];

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.6;

    /// 🔑 Get used icon codePoints
    final categoryBox = Hive.box<CategoryModel>('categories');
    final usedIcons = categoryBox.values
        .map((c) => c.iconCodePoint)
        .toSet();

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
              'Select Icon',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: maxHeight,
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: icons.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final icon = icons[index];
                  final isUsed = usedIcons.contains(icon.codePoint);

                  return GestureDetector(
                    onTap: isUsed
                        ? null
                        : () => Navigator.pop(context, icon),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isUsed
                            ? AppColors.background.withOpacity(0.4)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: isUsed
                            ? AppColors.textSecondary.withOpacity(0.4)
                            : AppColors.textPrimary,
                      ),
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
