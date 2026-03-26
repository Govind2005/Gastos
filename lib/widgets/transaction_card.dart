import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction_model.dart';
import '../models/category_model.dart';

class TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = transaction.amountInPaise / 100;
    final time = TimeOfDay.fromDateTime(transaction.dateTime);

    // Hive boxes
    final categoryBox = Hive.box<CategoryModel>('categories');
    final merchantCategoryBox = Hive.box<String>('merchantCategory');

    // Resolve category
    CategoryModel? category;
    if (transaction.categoryId != null) {
      category = categoryBox.get(transaction.categoryId);
    }
    category ??= categoryBox.values.firstWhere(
          (c) => c.name == 'Other',
      orElse: () => CategoryModel(
        id: 'other',
        name: 'Other',
        colorValue: Colors.grey.value,
        iconCodePoint: Icons.receipt_long.codePoint,
      ),
    );

    String _normalizeMerchant(String merchant) {
      return merchant
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }

    return GestureDetector(
      onTap: onEdit,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            // CATEGORY ICON
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: category.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(category.icon, color: category.color, size: 22),
            ),
      
            const SizedBox(width: 12),
      
            // TEXT CONTENT
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Merchant name
                  Text(
                    transaction.merchant ?? 'Unknown',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
      
                  // CATEGORY / CONFIRM BUTTON
                  transaction.confirmCategory ?? false
                      ? Text(
                    '${time.format(context)} • ${category.name}',
                    style: theme.textTheme.bodySmall,
                  )
                      : GestureDetector(
                    onTap: () async {
                      // Show category picker dialog
                      final selected = await showDialog<CategoryModel>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Select Category'),
                          content: SizedBox(
                            width: double.maxFinite,
                            child: ListView(
                              shrinkWrap: true,
                              children: categoryBox.values
                                  .map(
                                    (c) => ListTile(
                                  leading: Icon(c.icon, color: c.color),
                                  title: Text(c.name),
                                  onTap: () {
                                    Navigator.pop(context, c);
                                  },
                                ),
                              )
                                  .toList(),
                            ),
                          ),
                        ),
                      );
      
                      if (selected != null) {
                        // Update Hive transaction
                        transaction.categoryId = selected.id;
                        transaction.confirmCategory = true;
                        await transaction.save();
      
                        // Save merchant -> category in Hive for persistence
                        if (transaction.merchant != null) {
                          final normalized =
                          _normalizeMerchant(transaction.merchant!);
                          await merchantCategoryBox.put(
                              normalized, selected.id);
                        }
      
                        // Show popup
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Category confirmed!'),
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 8),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Confirm Category',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      
            // AMOUNT
            Text(
              '-₹${amount.toStringAsFixed(2)}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
      
            // DELETE BUTTON
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
