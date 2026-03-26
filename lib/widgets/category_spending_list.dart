import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../theme/app_colors.dart';

class CategorySpendingList extends StatelessWidget {
  final int month;
  final int year;

  const CategorySpendingList({
    super.key,
    required this.month,
    required this.year,
  });

  void _editBudgetDialog(
    BuildContext context, String categoryId, BudgetModel budget, VoidCallback refresh) {
  // Display current budget in rupees
  final currentBudgetRupees = (budget.categoryBudgetsInPaise[categoryId] ?? 0) ~/ 100;
  final TextEditingController controller =
      TextEditingController(text: currentBudgetRupees.toString());

  showDialog(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: const Text('Edit Category Budget'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter new budget in ₹',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final input = int.tryParse(controller.text);
              if (input == null || input < 0) return;

              final oldBudget = budget.categoryBudgetsInPaise[categoryId] ?? 0;
              final diff = (input * 100) - oldBudget; // convert to paise

              // Check if 'other' has enough budget for increase
              if (diff > 0 && (budget.categoryBudgetsInPaise['other'] ?? 0) < diff) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Not enough budget in Other')));
                return;
              }

              // Update budgets
              budget.categoryBudgetsInPaise[categoryId] =
                  (budget.categoryBudgetsInPaise[categoryId] ?? 0) + diff;
              budget.categoryBudgetsInPaise['other'] =
                  (budget.categoryBudgetsInPaise['other'] ?? 0) - diff;

              budget.save(); // Save changes

              Navigator.pop(context);

              refresh(); // trigger rebuild to see updated value
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final txBox = Hive.box<TransactionModel>('transactions');
    final categoryBox = Hive.box<CategoryModel>('categories');
    final budgetBox = Hive.box<BudgetModel>('budgets');

    final monthId = '$year-${month.toString().padLeft(2, '0')}';
    final budget = budgetBox.get(monthId);

    if (budget == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'No budget set for this month',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    // Ensure all categories exist in budget map
    for (final cat in categoryBox.values) {
      budget.categoryBudgetsInPaise.putIfAbsent(cat.id, () => 0);
    }
    budget.categoryBudgetsInPaise.putIfAbsent('other', () => budget.totalBudgetInPaise);

    // Calculate spent by category
    final monthlyTx = txBox.values.where(
        (tx) => tx.dateTime.year == year && tx.dateTime.month == month);

    final Map<String, int> spentByCategory = {};
    for (final tx in monthlyTx) {
      final id = tx.categoryId ?? 'other';
      spentByCategory[id] = (spentByCategory[id] ?? 0) + tx.amountInPaise;
    }

    return Column(
      children: categoryBox.values.map((category) {
        final categoryId = category.id;
        final allocated = budget.categoryBudgetsInPaise[categoryId] ?? 0;
        final spent = spentByCategory[categoryId] ?? 0;

        final percent = allocated > 0 ? (spent / allocated).clamp(0.0, 1.0) : 0.0;
        final overBudget = spent > allocated;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: overBudget
                ? Border.all(color: Colors.redAccent.withOpacity(0.4))
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: category.color.withOpacity(0.2),
                    child: Icon(category.icon ?? Icons.category, color: category.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      category.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    '₹${(spent / 100).toStringAsFixed(0)} / ₹${(allocated / 100).toStringAsFixed(0)}',
                    style: TextStyle(color: overBudget ? Colors.redAccent : AppColors.textSecondary),
                  ),
                  if (categoryId != 'other')
                    IconButton(
                      icon: const Icon(Icons.edit, size: 20),
                      onPressed: () => _editBudgetDialog(context, categoryId, budget, () {
                        (context as Element).markNeedsBuild();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: percent,
                minHeight: 6,
                backgroundColor: Colors.white12,
                color: category.color,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
