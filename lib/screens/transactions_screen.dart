import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../widgets/transaction_card.dart';
import '../widgets/date_header.dart';
import '../widgets/transaction_search_bar.dart';
import '../widgets/transaction_category_filter.dart';
import '../widgets/transaction_confirm_filter.dart';
import '../widgets/transaction_type_filter.dart' as type;
import '../widgets/edit_transaction_screen.dart';
import 'add_transaction_screen.dart';


class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String searchQuery = '';
  CategoryModel? selectedCategory;
  bool? confirmFilter; // null = all, true = confirmed, false = unconfirmed
  String? typeFilter;

  Map<DateTime, List<TransactionModel>> groupedTransactions = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyFilters());
    Hive.box<TransactionModel>('transactions').listenable().addListener(_applyFilters);
  }

  void _applyFilters() {
    final box = Hive.box<TransactionModel>('transactions');

    final filtered = box.values.where((tx) {
      final matchesSearch =
          tx.merchant?.toLowerCase().contains(searchQuery.toLowerCase()) ?? true;

      final matchesCategory =
          selectedCategory == null || tx.categoryId == selectedCategory!.id;

      final matchesConfirm =
          confirmFilter == null || tx.confirmCategory == confirmFilter;
      final matchesType =
          typeFilter == null || tx.type == typeFilter;

      return matchesSearch && matchesCategory && matchesConfirm && matchesType;
    }).toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    final grouped = <DateTime, List<TransactionModel>>{};
    for (final tx in filtered) {
      final date = DateTime(tx.dateTime.year, tx.dateTime.month, tx.dateTime.day);
      grouped.putIfAbsent(date, () => []).add(tx);
    }

    setState(() => groupedTransactions = grouped);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // SEARCH BAR
              TransactionSearchBar(
                onChanged: (value) {
                  searchQuery = value;
                  _applyFilters();
                },
              ),

              // CATEGORY FILTER
              TransactionCategoryFilter(
                selectedCategory: selectedCategory,
                onChanged: (category) {
                  selectedCategory = category;
                  _applyFilters();
                },
              ),

              // CONFIRM CATEGORY FILTER
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start, // labels align nicely
                  children: [
                    // LEFT: TYPE
                    Expanded(
                      child: type.TransactionTypeFilter(
                        value: typeFilter,
                        onChanged: (value) {
                          setState(() {
                            typeFilter = value;
                          });
                          _applyFilters();
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    // RIGHT: STATUS
                    Expanded(
                      child: TransactionConfirmFilter(
                        value: confirmFilter,
                        onChanged: (val) {
                          setState(() {
                            confirmFilter = val;
                          });
                          _applyFilters();
                        },
                      ),
                    ),
                  ],
                ),
              ),


              const SizedBox(height: 8),

              // TRANSACTION LIST
              for (final entry in groupedTransactions.entries) ...[
                DateHeader(label: _formatDate(entry.key)),
                Center(
                  child: Column(
                    children: [
                      for (final tx in entry.value) ...[
                        TransactionCard(
                          transaction: tx,
                          onDelete: () async {
                            await tx.delete();
                          },
                          onEdit: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => EditTransactionScreen(transaction: tx)) ,
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // ----------------- HELPERS -----------------

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));

    if (_isSameDay(date, now)) return 'Today';
    if (_isSameDay(date, yesterday)) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
