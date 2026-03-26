import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../theme/app_colors.dart';

class TotalSpentCard extends StatefulWidget {
  final int month;
  final int year;

  const TotalSpentCard({
    super.key,
    required this.month,
    required this.year,
  });

  @override
  State<TotalSpentCard> createState() => _TotalSpentCardState();
}

class _TotalSpentCardState extends State<TotalSpentCard> {
  final TextEditingController _controller = TextEditingController();

  void _editTotalBudgetDialog(BudgetModel budget) {
    final TextEditingController editController = TextEditingController(
      text: (budget.totalBudgetInPaise / 100).toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Edit Total Budget'),
          content: TextField(
            controller: editController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: 'Enter new total budget in ₹',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final input = double.tryParse(editController.text);
                if (input == null || input <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid input')),
                  );
                  return;
                }

                final diff =
                    (input * 100).toInt() - budget.totalBudgetInPaise;

                if (diff < 0) {
                  final otherAmount =
                      budget.categoryBudgetsInPaise['other'] ?? 0;
                  if (otherAmount < -diff) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Not enough amount in "Other" category',
                        ),
                      ),
                    );
                    return;
                  }
                }

                budget.totalBudgetInPaise = (input * 100).toInt();
                budget.categoryBudgetsInPaise['other'] =
                    (budget.categoryBudgetsInPaise['other'] ?? 0) + diff;

                await budget.save();

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Budget updated')),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNoBudgetInput(Box<CategoryModel> categoryBox) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                hintText: 'Enter budget for this month',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(_controller.text);
              if (amount == null || amount <= 0) return;

              final budgetBox = Hive.box<BudgetModel>('budgets');

              final Map<String, int> categoryBudgets = {
                'other': (amount * 100).toInt(),
              };

              for (final cat in categoryBox.values) {
                if (cat.id != 'other') {
                  categoryBudgets[cat.id] = 0;
                }
              }

              final monthId =
                  '${widget.year}-${widget.month.toString().padLeft(2, '0')}';

              final newBudget = BudgetModel(
                monthId: monthId,
                year: widget.year,
                month: widget.month,
                totalBudgetInPaise: (amount * 100).toInt(),
                categoryBudgetsInPaise: categoryBudgets,
              );

              await budgetBox.put(monthId, newBudget);
              _controller.clear();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgetBox = Hive.box<BudgetModel>('budgets');
    final categoryBox = Hive.box<CategoryModel>('categories');
    final transactionBox =
        Hive.box<TransactionModel>('transactions');

    final monthId =
        '${widget.year}-${widget.month.toString().padLeft(2, '0')}';

    return ValueListenableBuilder<Box<BudgetModel>>(
      valueListenable: budgetBox.listenable(),
      builder: (context, box, _) {
        final budget = box.get(monthId);

        if (budget == null) {
          return _buildNoBudgetInput(categoryBox);
        }

        /// ✅ ACTUAL SPENT CALCULATION
        final spentInPaise = transactionBox.values
            .where((tx) =>
                tx.dateTime.year == widget.year &&
                tx.dateTime.month == widget.month)
            .fold<int>(
              0,
              (sum, tx) => sum + tx.amountInPaise,
            );

        final totalInPaise = budget.totalBudgetInPaise;

        final spent = spentInPaise / 100;
        final total = totalInPaise / 100;

        final percent = totalInPaise == 0
            ? 0.0
            : spentInPaise / totalInPaise;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'TOTAL SPENT',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          onPressed: () =>
                              _editTotalBudgetDialog(budget),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${spent.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '/ ₹${total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Left to spend: ₹${(total - spent).clamp(0, total).toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 70,
                height: 70,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: percent.clamp(0, 1),
                      strokeWidth: 8,
                      backgroundColor: Colors.white12,
                      color: AppColors.primary,
                    ),
                    Center(
                      child: Text(
                        '${(percent * 100).clamp(0, 999).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
