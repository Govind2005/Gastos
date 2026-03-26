import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 3) // make sure this is unique
class BudgetModel extends HiveObject {
  /// Format: "YYYY-MM" (e.g. "2025-10")
  @HiveField(0)
  final String monthId;

  @HiveField(1)
  final int year;

  @HiveField(2)
  final int month;

  /// Total monthly budget (stored in paise)
  @HiveField(3)
  int totalBudgetInPaise;

  /// categoryId -> allocated budget (in paise)
  /// Includes the special "other" category
  @HiveField(4)
  Map<String, int> categoryBudgetsInPaise;

  BudgetModel({
    required this.monthId,
    required this.year,
    required this.month,
    required this.totalBudgetInPaise,
    Map<String, int>? categoryBudgetsInPaise,
  }) : categoryBudgetsInPaise = categoryBudgetsInPaise ?? {};
}
