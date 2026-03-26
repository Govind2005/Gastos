import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../models/category_model.dart';

class TransactionMetaSection extends StatefulWidget {
  final void Function(CategoryModel?, String, DateTime) onChanged;
  final CategoryModel? initialCategory;
  final String initialMerchant;
  final DateTime? initialDateTime;

  const TransactionMetaSection({
    super.key,
    required this.onChanged,
    this.initialCategory,
    this.initialMerchant = '',
    this.initialDateTime,
  });

  @override
  State<TransactionMetaSection> createState() => TransactionMetaSectionState();
}

class TransactionMetaSectionState extends State<TransactionMetaSection> {
  final TextEditingController _merchantController = TextEditingController();
  CategoryModel? _selectedCategory;
  DateTime _selectedDateTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _merchantController.text = widget.initialMerchant;
    _selectedDateTime = widget.initialDateTime ?? DateTime.now();

    _merchantController.addListener(_notifyParent);
  }

  @override
  void dispose() {
    _merchantController.dispose();
    super.dispose();
  }

  void _notifyParent() {
    widget.onChanged(_selectedCategory, _merchantController.text, _selectedDateTime);
  }

  Future<void> _pickCategory() async {
    final box = Hive.box<CategoryModel>('categories');
    final selected = await showDialog<CategoryModel>(
      context: context,
      builder: (context) {
        final categories = box.values.toList();
        return AlertDialog(
          title: const Text('Select Category'),
          content: SizedBox(
            width: double.maxFinite,
            child: categories.isEmpty
                ? const Center(child: Text('No categories yet'))
                : ListView.separated(
              shrinkWrap: true,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final cat = categories[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: cat.color,
                    child: Icon(cat.icon, color: Colors.white),
                  ),
                  title: Text(cat.name),
                  onTap: () => Navigator.pop(context, cat),
                );
              },
            ),
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedCategory = selected;
      });
      _notifyParent();
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
    _notifyParent();
  }

  String get _formattedDateTime =>
      DateFormat('dd MMM yyyy, hh:mm a').format(_selectedDateTime);

  void clear() {
    setState(() {
      _selectedCategory = null;
      _merchantController.clear();
      _selectedDateTime = DateTime.now();
    });
    _notifyParent();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            _MetaRow(
              icon: _selectedCategory?.icon ?? Icons.category_outlined,
              iconBgColor: _selectedCategory?.color.withOpacity(0.2) ?? const Color(0x332196F3),
              iconColor: _selectedCategory?.color ?? const Color(0xFF64B5F6),
              label: 'Category',
              value: _selectedCategory?.name ?? 'Select category',
              onTap: _pickCategory,
            ),
            const _Divider(),
            _MerchantRow(controller: _merchantController),
            const _Divider(),
            _MetaRow(
              icon: Icons.calendar_today_outlined,
              iconBgColor: const Color(0x33EF6C00),
              iconColor: const Color(0xFFFFB74D),
              label: 'Date & Time',
              value: _formattedDateTime,
              onTap: _pickDateTime,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _MetaRow({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white60,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 20, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}

class _MerchantRow extends StatelessWidget {
  final TextEditingController controller;

  const _MerchantRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0x334A148C),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.storefront_outlined, size: 20, color: Color(0xFFCE93D8)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Merchant',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white60,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                TextField(
                  controller: controller,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Add merchant',
                    hintStyle: TextStyle(color: Colors.white38),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 72),
      child: Divider(height: 1),
    );
  }
}
