import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction_model.dart';
import '../models/category_model.dart';

class EditTransactionScreen extends StatefulWidget {
  final TransactionModel transaction;

  const EditTransactionScreen({
    super.key,
    required this.transaction,
  });

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  late TextEditingController amountController;
  late TextEditingController merchantController;

  String? selectedCategoryId;
  String selectedType = 'manual'; // sms | manual
  late DateTime selectedDateTime;
  bool confirmCategory = false;

  @override
  void initState() {
    super.initState();

    amountController = TextEditingController(
      text: (widget.transaction.amountInPaise / 100).toStringAsFixed(2),
    );

    merchantController = TextEditingController(
      text: widget.transaction.merchant ?? '',
    );

    selectedCategoryId = widget.transaction.categoryId;
    selectedDateTime = widget.transaction.dateTime;
    confirmCategory = widget.transaction.confirmCategory ?? false;

    // Safety guard
    const allowedTypes = ['sms', 'manual'];
    selectedType = allowedTypes.contains(widget.transaction.type)
        ? widget.transaction.type!
        : 'manual';
  }

  @override
  void dispose() {
    amountController.dispose();
    merchantController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    final amount = double.tryParse(amountController.text);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    widget.transaction
      ..amountInPaise = (amount * 100).round()
      ..merchant = merchantController.text.trim()
      ..categoryId = selectedCategoryId
      ..type = selectedType
      ..confirmCategory = confirmCategory
      ..dateTime = selectedDateTime;

    await widget.transaction.save();
    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        selectedDateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          selectedDateTime.hour,
          selectedDateTime.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
    );

    if (picked != null) {
      setState(() {
        selectedDateTime = DateTime(
          selectedDateTime.year,
          selectedDateTime.month,
          selectedDateTime.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryBox = Hive.box<CategoryModel>('categories');
    final time = TimeOfDay.fromDateTime(selectedDateTime);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Transaction'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveTransaction,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // AMOUNT
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₹ ',
              ),
            ),

            const SizedBox(height: 12),

            // MERCHANT
            TextField(
              controller: merchantController,
              decoration: const InputDecoration(
                labelText: 'Merchant',
              ),
            ),

            const SizedBox(height: 12),

            // CATEGORY
            DropdownButtonFormField<String>(
              value: selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Category',
              ),
              items: categoryBox.values.map((c) {
                return DropdownMenuItem<String>(
                  value: c.id,
                  child: Text(c.name),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  selectedCategoryId = val;
                  confirmCategory = true;
                });
              },
            ),

            const SizedBox(height: 12),

            // TYPE
            DropdownButtonFormField<String>(
              value: selectedType,
              decoration: const InputDecoration(
                labelText: 'Transaction Source',
              ),
              items: const [
                DropdownMenuItem(value: 'sms', child: Text('SMS')),
                DropdownMenuItem(value: 'manual', child: Text('Manual')),
              ],
              onChanged: (val) {
                if (val == null) return;
                setState(() => selectedType = val);
              },
            ),

            const SizedBox(height: 12),

            // CONFIRM CATEGORY
            SwitchListTile(
              title: const Text('Category Confirmed'),
              value: confirmCategory,
              onChanged: (val) {
                setState(() => confirmCategory = val);
              },
            ),

            const SizedBox(height: 12),

            // DATE
            ListTile(
              title: Text(
                'Date: ${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),

            // TIME
            ListTile(
              title: Text(
                'Time: ${time.format(context)}',
              ),
              trailing: const Icon(Icons.access_time),
              onTap: _pickTime,
            ),
          ],
        ),
      ),
    );
  }
}
