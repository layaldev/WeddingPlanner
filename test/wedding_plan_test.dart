import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner/models/wedding_plan.dart';

void main() {
  test('default sample from the proposal: 18,500 spent, 1,500 left', () {
    final plan = WeddingPlan();
    expect(plan.totalExpenses, 18500);
    expect(plan.remaining, 1500);
    expect(plan.isOverBudget, false);
  });

  test('unticked expenses are not counted', () {
    final plan = WeddingPlan();
    plan.expenses.last.included = true; // Other expenses +1000
    expect(plan.totalExpenses, 19500);
    expect(plan.remaining, 500);
  });

  test('over budget is detected', () {
    final plan = WeddingPlan()..budget = 10000;
    expect(plan.remaining, -8500);
    expect(plan.isOverBudget, true);
  });

  test('money formatting', () {
    expect(money(20000), '\$20,000');
    expect(money(-8500), '-\$8,500');
    expect(money(1234.5), '\$1,234.50');
  });
}
