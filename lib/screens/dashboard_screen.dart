import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../theme/app_colors.dart';
import '../widgets/pie_graph.dart';

enum TimeRange { today, week, month }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  TimeRange _range = TimeRange.month;

  DateTime get _now => DateTime.now();

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isSameWeek(DateTime date) {
    final startOfWeek = _now.subtract(Duration(days: _now.weekday - 1));
    return date.isAfter(startOfWeek.subtract(const Duration(seconds: 1))) &&
        date.isBefore(_now.add(const Duration(days: 1)));
  }

  int _calculateSpent(List<TransactionModel> txns) {
    int total = 0;

    for (final t in txns) {
      if (_range == TimeRange.today && _isSameDay(t.dateTime, _now)) {
        total += t.amountInPaise;
      } else if (_range == TimeRange.week && _isSameWeek(t.dateTime)) {
        total += t.amountInPaise;
      } else if (_range == TimeRange.month &&
          t.dateTime.year == _now.year &&
          t.dateTime.month == _now.month) {
        total += t.amountInPaise;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              const SizedBox(height: 16),

              // Time Toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: TimeRange.values.map((r) {
                    final selected = _range == r;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _range = r),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            r == TimeRange.today
                                ? 'Today'
                                : r == TimeRange.week
                                ? 'This Week'
                                : 'This Month',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: selected
                                  ? AppColors.background
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 24),

              // TOTAL SPENT CARD
              ValueListenableBuilder<Box<TransactionModel>>(
                valueListenable: Hive.box<TransactionModel>(
                  'transactions',
                ).listenable(),
                builder: (_, txnBox, __) {
                  final spentPaise = _calculateSpent(txnBox.values.toList());
                  final spent = spentPaise / 100;

                  return ValueListenableBuilder<Box<BudgetModel>>(
                    valueListenable: Hive.box<BudgetModel>(
                      'budgets',
                    ).listenable(),
                    builder: (_, budgetBox, __) {
                      BudgetModel? budget;

                      if (_range == TimeRange.month) {
                        final id =
                            '${_now.year}-${_now.month.toString().padLeft(2, '0')}';
                        budget = budgetBox.get(id);
                      }

                      final totalBudget =
                          (budget?.totalBudgetInPaise ?? 0) / 100;
                      final percent = totalBudget == 0
                          ? 0.0
                          : spent / totalBudget;

                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TOTAL SPENT',
                              style: TextStyle(
                                letterSpacing: 1,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),

                            Center(
                              child: Text(
                                '₹${spent.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),

                            // MONTH-ONLY BUDGET INFO
                            if (_range == TimeRange.month &&
                                budget != null) ...[
                              const SizedBox(height: 16),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Monthly Budget',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    '₹${totalBudget.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: percent.clamp(0, 1),
                                  minHeight: 10,
                                  backgroundColor: Colors.white12,
                                  color: AppColors.primary,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '₹${(totalBudget - spent).clamp(0, totalBudget).toStringAsFixed(0)} remaining',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 24),
              const Text(
                'Where your money went',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              PieGraph(
                from: _range == TimeRange.today
                    ? DateTime(_now.year, _now.month, _now.day)
                    : _range == TimeRange.week
                    ? _now.subtract(Duration(days: _now.weekday - 1))
                    : DateTime(_now.year, _now.month, 1),
                to: _now,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
