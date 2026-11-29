import 'package:flutter_test/flutter_test.dart';

import 'package:wedding_planner/models/wedding_estimate.dart';
import 'package:wedding_planner/models/wedding_plan.dart';

void main() {
  group(
    'Estimator acceptance',
    () {
      test('an empty plan costs zero and has no budget-derived guest limit',
          () {
        final estimate = estimateWedding(_plan(101, 15000.50));
        expect(estimate.lineCosts, everyElement(0));
        expect(estimate.total, 0);
        expect(estimate.remaining, 15000.50);
        expect(estimate.affordableGuests, isNull);
        expect(estimate.suggestions, isEmpty);
      });

      test('calculates all 12 expense lines in catalog order', () {
        final plan = _plan(101, 13048);
        for (final selection in plan.selections) {
          selection.option = selection.category.options.first;
          selection.included = true;
        }

        final estimate = estimateWedding(plan);
        expect(estimate.lineCosts,
            [3500, 3535, 808, 303, 850, 1000, 1000, 600, 900, 150, 202, 200]);
        expect(estimate.total, 13048);
        expect(estimate.remaining, 0);
        expect(estimate.isOverBudget, isFalse);
        expect(estimate.overBudgetAmount, 0);
        expect(estimate.suggestions, isEmpty);
      });

      test('exclusion and explicit None each contribute zero', () {
        final plan = _plan(100, 10000);
        _select(plan, 'Venue', 'Outdoor garden');
        _select(plan, 'Drinks', 'None');
        final estimate = estimateWedding(plan);

        expect(estimate.lineCosts, [6500, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
        expect(estimate.total, 6500);
        plan.guests = 300;
        expect(estimateWedding(plan).total, 6500);
      });

      test('changes per-guest costs and preserves a budget with cents', () {
        final plan = _plan(200, 15000.50);
        _select(plan, 'Venue', 'Outdoor garden');
        _select(plan, 'Catering', 'Traditional Lebanese buffet');
        _select(plan, 'Wedding cake', 'Traditional');

        final withinBudget = estimateWedding(plan);
        expect(withinBudget.total, 14100);
        expect(withinBudget.remaining, 900.50);
        plan.guests = 250;
        final overBudget = estimateWedding(plan);
        expect(overBudget.total, 16000);
        expect(overBudget.remaining, -999.50);
        expect(overBudget.overBudgetAmount, 999.50);
      });

      test('rounds table counts up and respects the next table cost', () {
        final plan = _plan(100, 800);
        _select(plan, 'Decorations', 'Basic');

        expect(estimateWedding(plan).total, 800);
        expect(estimateWedding(plan).affordableGuests, 100);
        plan.guests = 101;
        expect(estimateWedding(plan).total, 850);
      });

      test('guest search respects budget, venue capacity and planning limit',
          () {
        final plan = _plan(200, 13500);
        _select(plan, 'Venue', 'Outdoor garden');
        _select(plan, 'Catering', 'Traditional Lebanese buffet');

        expect(estimateWedding(plan).affordableGuests, 200);
        plan.budget = 100000;
        expect(estimateWedding(plan).affordableGuests, 400);
        plan.venue.included = false;
        expect(estimateWedding(plan).affordableGuests, 1000);
      });

      test('distinguishes no feasible guests from no budget guest limit', () {
        final plan = _plan(200, 6499);
        _select(plan, 'Venue', 'Outdoor garden');

        expect(estimateWedding(plan).affordableGuests, 0);
        plan.budget = 6500;
        expect(estimateWedding(plan).affordableGuests, isNull);
      });

      test('suggestions report exact savings and omit undersized venues', () {
        final plan = _plan(450, 8000);
        _select(plan, 'Venue', 'Hotel ballroom');
        _select(plan, 'Catering', 'Premium mixed buffet');

        final suggestions = estimateWedding(plan).suggestions;
        final venueSuggestion = suggestions
            .where((suggestion) => suggestion.category == 'Venue')
            .single;
        expect(venueSuggestion.alternative, 'Beach resort');
        expect(venueSuggestion.savings, 2000);
        expect(
          suggestions.any((suggestion) =>
              suggestion.alternative == 'Traditional Lebanese buffet' &&
              suggestion.savings == 18000),
          isTrue,
        );
        expect(suggestions.map((suggestion) => suggestion.savings),
            [18000, 11250, 2000]);
        expect(plan.venue.option?.name, 'Hotel ballroom');
      });

      test('an undersized venue contributes no cost even before revalidation',
          () {
        final plan = _plan(301, 10000);
        _select(plan, 'Venue', 'Wedding hall');
        expect(estimateWedding(plan).total, 0);
        expect(plan.venueOverCapacity, isTrue);
      });
    },
  );
}

WeddingPlan _plan(int guests, double budget) {
  return WeddingPlan()
    ..brideName = 'Sara'
    ..groomName = 'Omar'
    ..date = DateTime.now().add(const Duration(days: 30))
    ..guests = guests
    ..budget = budget;
}

void _select(WeddingPlan plan, String category, String packageName) {
  final selection =
      plan.selections.firstWhere((item) => item.category.name == category);
  selection.option = selection.category.options
      .firstWhere((option) => option.name == packageName);
  selection.included = true;
}
