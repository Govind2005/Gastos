import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../theme/app_colors.dart';

class PieGraph extends StatelessWidget {
  final DateTime from;
  final DateTime to;

  const PieGraph({super.key, required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Box<TransactionModel>>(
      valueListenable:
          Hive.box<TransactionModel>('transactions').listenable(),
      builder: (_, txnBox, __) {
        final txns = txnBox.values.where((t) {
          return t.dateTime.isAfter(from.subtract(const Duration(seconds: 1))) &&
              t.dateTime.isBefore(to.add(const Duration(seconds: 1)));
        }).toList();

        if (txns.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Text(
                'No data',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          );
        }

        final Map<String, int> categoryTotals = {};
        int total = 0;

        for (final t in txns) {
          final id = t.categoryId ?? 'other';
          categoryTotals[id] =
              (categoryTotals[id] ?? 0) + t.amountInPaise;
          total += t.amountInPaise;
        }

        return ValueListenableBuilder<Box<CategoryModel>>(
          valueListenable:
              Hive.box<CategoryModel>('categories').listenable(),
          builder: (_, catBox, __) {
            final List<_PieSegment> segments = [];

            categoryTotals.forEach((key, value) {
              final color = catBox.get(key)?.color ?? Colors.grey;
              final percent = value / total;
              final name = catBox.get(key)?.name ?? 'Other';
              segments.add(_PieSegment(name: name, color: color, percent: percent));
            });

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: SizedBox(
                      width: 140,
                      height: 140,
                      child: CustomPaint(
                        painter: _PieChartPainter(segments),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Categories listed vertically
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: segments.map((seg) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: seg.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${seg.name} (${(seg.percent * 100).toStringAsFixed(0)}%)',
                              style: const TextStyle(
                                  color: AppColors.textPrimary, fontSize: 14),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _PieSegment {
  final String name;
  final Color color;
  final double percent;

  _PieSegment({required this.name, required this.color, required this.percent});
}

class _PieChartPainter extends CustomPainter {
  final List<_PieSegment> segments;

  _PieChartPainter(this.segments);

  @override
  void paint(Canvas canvas, Size size) {
    double startAngle = -90 * 3.1415926 / 180;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    for (var seg in segments) {
      paint.color = seg.color;
      final sweepAngle = seg.percent * 2 * 3.1415926;
      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }

    // Draw center hole
    final holePaint = Paint()..color = AppColors.surface;
    canvas.drawCircle(size.center(Offset.zero), 50, holePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
