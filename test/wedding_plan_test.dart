import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner/models/service_catalog.dart';
import 'package:wedding_planner/models/wedding_plan.dart';

void main() {
  test('all twelve categories start unchecked without a package', () {
    final plan = WeddingPlan();
    expect(plan.selections, hasLength(12));
    expect(plan.selections.map((item) => item.category.name).toSet(),
        hasLength(12));
    expect(plan.selections.map((item) => item.option), everyElement(isNull));
    expect(plan.selections.map((item) => item.included), everyElement(isFalse));
    expect(plan.venueCapacity, isNull);
  });

  test('each venue fits at its seated limit and is excluded above it', () {
    final plan = WeddingPlan();
    expect(venueCategory.options.map((option) => option.capacity),
        [300, 400, 500, 600]);
    for (final option in venueCategory.options) {
      final capacity = option.capacity!;
      plan.guests = capacity;
      plan.venue.option = option;
      plan.venue.included = true;
      expect(plan.venueCapacity, capacity);
      expect(plan.venueOverCapacity, isFalse);

      plan.guests++;
      expect(plan.venueCapacity, isNull);
      expect(plan.venueOverCapacity, isTrue);
      plan.revalidateVenue();
      expect(plan.venue.included, isFalse);
      expect(plan.venue.option, option);
    }
  });

  test('bridal beauty packages have fixed prices', () {
    expect(bridalBeautyCategory.options.map((option) => option.price),
        [200, 750, 1100]);
    expect(bridalBeautyCategory.options.map((option) => option.unit),
        everyElement(PriceUnit.fixed));
  });

  test('reset clears input and restores catalog defaults', () {
    final plan = WeddingPlan()
      ..brideName = 'Sara'
      ..groomName = 'Omar'
      ..date = DateTime(2027, 6, 20)
      ..guests = 120
      ..budget = 10000;
    plan.venue.option = venueCategory.options[1];
    plan.venue.included = true;

    plan.reset();

    expect(plan.hasDetails, isFalse);
    expect(plan.brideName, isEmpty);
    expect(plan.groomName, isEmpty);
    expect(plan.date, isNull);
    expect(plan.guests, 0);
    expect(plan.budget, 0);
    expect(plan.selections.map((item) => item.option), everyElement(isNull));
    expect(plan.selections.map((item) => item.included), everyElement(isFalse));
  });

  test('money formatting', () {
    expect(money(20000), '\$20,000');
    expect(money(-8500), '-\$8,500');
    expect(money(1234.5), '\$1,234.50');
  });
}
