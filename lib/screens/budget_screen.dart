import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:gastos_app/widgets/category_spending_list.dart';
import 'package:gastos_app/widgets/total_budget.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../theme/app_colors.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final label = DateFormat.yMMMM().format(DateTime(_year, _month));

    return Scaffold(

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Row(
                      children: [
                        DropdownButton<int>(
                          value: _month,
                          items: List.generate(
                            12,
                            (i) => DropdownMenuItem(
                              value: i + 1,
                              child: Text(
                                DateFormat.MMMM().format(DateTime(0, i + 1)),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold, // Bolder text
                                  fontSize: 20, // Larger font size
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          onChanged: (v) {
                            setState(() {
                              _month = v!;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<int>(
                          value: _year,
                          items: List.generate(
                            21,
                            (i) => DropdownMenuItem(
                              value: 2020 + i,
                              child: Text(
                                '${2020 + i}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold, // Bolder text
                                  fontSize: 20, // Larger font size
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          onChanged: (v) {
                            setState(() {
                              _year = v!;
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                /// Total Spent Card (reacts to budget & transaction changes)
                ValueListenableBuilder<Box<BudgetModel>>(
                  valueListenable: Hive.box<BudgetModel>('budgets').listenable(),
                  builder: (_, __, ___) {
                    return TotalSpentCard(
                      month: _month,
                      year: _year,
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Categories Heading
                const Padding(
                  padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
                  child: Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),

                /// Category Spending List (reacts to transaction + budget changes)
                ValueListenableBuilder<Box<BudgetModel>>(
                  valueListenable: Hive.box<BudgetModel>('budgets').listenable(),
                  builder: (_, __, ___) {
                    return ValueListenableBuilder<Box<TransactionModel>>(
                      valueListenable:
                          Hive.box<TransactionModel>('transactions').listenable(),
                      builder: (_, __, ___) {
                        return CategorySpendingList(
                          month: _month,
                          year: _year,
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
