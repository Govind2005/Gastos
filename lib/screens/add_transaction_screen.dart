import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../widgets/primary_action_button.dart';
import '../widgets/transaction_meta_section.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../utils/sms_parser.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  // ---------- MANUAL STATE ----------
  final TextEditingController _amountController = TextEditingController();
  CategoryModel? _selectedCategory;
  String _merchant = '';
  DateTime _selectedDateTime = DateTime.now();
  final GlobalKey<TransactionMetaSectionState> _metaKey = GlobalKey();

  // ---------- SMS STATE ----------
  bool _isManual = true;
  final TextEditingController _smsController = TextEditingController();

  // ---------- HIVE MAP ----------
  final Box<String> merchantCategoryBox =
  Hive.box<String>('merchantCategory');

  // ---------- HELPERS ----------
  String _normalizeMerchant(String merchant) {
    return merchant
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  int _amountInPaise() {
    final text = _amountController.text.trim();
    final value = double.tryParse(text);
    if (value == null || value <= 0) return 0;
    return (value * 100).round();
  }

  void _clearForm() {
    _amountController.clear();
    _smsController.clear();
    _selectedCategory = null;
    _merchant = '';
    _selectedDateTime = DateTime.now();
    _metaKey.currentState?.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contentWidth = MediaQuery.of(context).size.width * 0.9;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: contentWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ---------- HEADER ----------
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close),
                            ),
                            Text(
                              'Add Expense',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton(
                              onPressed: _clearForm,
                              child: const Text(
                                'Clear',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ---------- MODE TOGGLE ----------
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _isManual = true),
                                child: Container(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _isManual
                                        ? Colors.green
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Manual',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _isManual
                                          ? Colors.black
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _isManual = false),
                                child: Container(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: !_isManual
                                        ? Colors.green
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Paste SMS',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: !_isManual
                                          ? Colors.black
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ---------- MANUAL ----------
                      if (_isManual) ...[
                        TextField(
                          controller: _amountController,
                          keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(
                            prefixText: '₹ ',
                            hintText: '0.00',
                            border: InputBorder.none,
                          ),
                        ),
                        const SizedBox(height: 32),
                        TransactionMetaSection(
                          key: _metaKey,
                          initialCategory: _selectedCategory,
                          initialMerchant: _merchant,
                          initialDateTime: _selectedDateTime,
                          onChanged: (category, merchant, dateTime) {
                            _selectedCategory = category;
                            _merchant = merchant;
                            _selectedDateTime = dateTime;
                          },
                        ),
                      ],

                      // ---------- SMS ----------
                      if (!_isManual)
                        TextField(
                          controller: _smsController,
                          maxLines: 6,
                          decoration: InputDecoration(
                            hintText: 'Paste bank SMS here',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),

                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ),

            // ---------- SAVE BUTTON ----------
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: contentWidth,
                  child: PrimaryActionButton(
                    label: 'Save Expense',
                    icon: Icons.check,
                    onPressed: () async {
                      final transactionBox =
                      Hive.box<TransactionModel>('transactions');

                      // ---------- SMS SAVE ----------
                      if (!_isManual) {
                        final smsText = _smsController.text.trim();
                        if (smsText.isEmpty) return;

                        final result = SmsParser.parse(smsText);
                        if (!result.isValid) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                              Text(result.error ?? 'Invalid SMS'),
                            ),
                          );
                          return;
                        }

                        String categoryId = 'other';
                        bool confirmCategory = false;

                        if (result.merchant != null &&
                            result.merchant!.trim().isNotEmpty) {
                          final normalized =
                          _normalizeMerchant(result.merchant!);
                          final mapped =
                          merchantCategoryBox.get(normalized);

                          if (mapped != null) {
                            categoryId = mapped;
                            confirmCategory = true;
                          }
                        }

                        await transactionBox.add(
                          TransactionModel(
                            amountInPaise: result.amountInPaise!,
                            merchant: result.merchant,
                            categoryId: categoryId,
                            dateTime: result.dateTime!,
                            type: 'sms',
                            confirmCategory: confirmCategory,
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Transaction saved!')),
                        );


                        _clearForm();
                        return;
                      }

                      // ---------- MANUAL SAVE ----------
                      final amount = _amountInPaise();
                      if (amount <= 0 || _selectedCategory == null) return;

                      await transactionBox.add(
                        TransactionModel(
                          amountInPaise: amount,
                          categoryId: _selectedCategory!.id,
                          merchant: _merchant,
                          dateTime: _selectedDateTime,
                          type: 'manual',
                          confirmCategory: true,
                        ),
                      );

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Transaction saved!')),
                      );



                      _clearForm();
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
