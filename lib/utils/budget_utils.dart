import 'package:hive/hive.dart';
import '../models/budget_model.dart';

class BudgetUtils {
  static const String otherCategoryId = 'other';

  static BudgetModel _getBudget(String monthId) {
    final box = Hive.box<BudgetModel>('budgets');
    final budget = box.get(monthId);

    if (budget == null) {
      throw Exception('Budget not found for $monthId');
    }

    // Ensure "other" always exists
    budget.categoryBudgetsInPaise.putIfAbsent(
      otherCategoryId,
      () => budget.totalBudgetInPaise,
    );

    return budget;
  }

  /// Increase a category budget by taking from "other"
  static void increaseCategoryBudget({
    required String monthId,
    required String categoryId,
    required int amountInPaise,
  }) {
    final budget = _getBudget(monthId);

    final other =
        budget.categoryBudgetsInPaise[otherCategoryId] ?? 0;

    if (amountInPaise <= 0) return;

    if (other < amountInPaise) {
      throw Exception('Not enough budget in Other');
    }

    budget.categoryBudgetsInPaise[otherCategoryId] =
        other - amountInPaise;

    budget.categoryBudgetsInPaise[categoryId] =
        (budget.categoryBudgetsInPaise[categoryId] ?? 0) +
            amountInPaise;

    budget.save();
  }

  /// Decrease a category budget and return money to "other"
  static void decreaseCategoryBudget({
    required String monthId,
    required String categoryId,
    required int amountInPaise,
  }) {
    final budget = _getBudget(monthId);

    final current =
        budget.categoryBudgetsInPaise[categoryId] ?? 0;

    if (amountInPaise <= 0) return;

    if (current < amountInPaise) {
      throw Exception('Cannot decrease more than allocated');
    }

    budget.categoryBudgetsInPaise[categoryId] =
        current - amountInPaise;

    budget.categoryBudgetsInPaise[otherCategoryId] =
        (budget.categoryBudgetsInPaise[otherCategoryId] ?? 0) +
            amountInPaise;

    budget.save();
  }

  /// Increase total budget → goes to "other"
  static void increaseTotalBudget({
    required String monthId,
    required int amountInPaise,
  }) {
    final budget = _getBudget(monthId);

    if (amountInPaise <= 0) return;

    budget.totalBudgetInPaise += amountInPaise;
    budget.categoryBudgetsInPaise[otherCategoryId] =
        (budget.categoryBudgetsInPaise[otherCategoryId] ?? 0) +
            amountInPaise;

    budget.save();
  }

  /// Decrease total budget → only allowed if "other" has enough
  static void decreaseTotalBudget({
    required String monthId,
    required int amountInPaise,
  }) {
    final budget = _getBudget(monthId);

    final other =
        budget.categoryBudgetsInPaise[otherCategoryId] ?? 0;

    if (amountInPaise <= 0) return;

    if (other < amountInPaise) {
      throw Exception(
        'Cannot reduce total budget: money already allocated',
      );
    }

    budget.totalBudgetInPaise -= amountInPaise;
    budget.categoryBudgetsInPaise[otherCategoryId] =
        other - amountInPaise;

    budget.save();
  }
}
