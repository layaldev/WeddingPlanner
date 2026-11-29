import 'service_catalog.dart';
import 'wedding_plan.dart';

class SavingsSuggestion {
  const SavingsSuggestion(this.category, this.alternative, this.savings);

  final String category;
  final String alternative;
  final int savings;
}

class WeddingEstimate {
  const WeddingEstimate({
    required this.lineCosts,
    required this.total,
    required this.remaining,
    required this.affordableGuests,
    required this.suggestions,
  });

  /// One entry per selection, including zero entries for excluded services.
  final List<int> lineCosts;
  final int total;
  final double remaining;

  /// Zero means no feasible guest count. Null means budget sets no guest limit.
  final int? affordableGuests;
  final List<SavingsSuggestion> suggestions;

  bool get isOverBudget => remaining < 0;

  double get overBudgetAmount => isOverBudget ? -remaining : 0;
}

const _planningGuestLimit = 1000;

int tablesForGuests(int guests) => (guests / 10).ceil();

WeddingEstimate estimateWedding(WeddingPlan plan) {
  final lineCosts = <int>[];
  var total = 0;
  for (final selection in plan.selections) {
    final cost = _selectionCost(plan, selection, plan.guests);
    lineCosts.add(cost);
    total += cost;
  }

  final remaining = plan.budget - total;
  return WeddingEstimate(
    lineCosts: lineCosts,
    total: total,
    remaining: remaining,
    affordableGuests: _affordableGuests(plan),
    suggestions: remaining < 0 ? _suggestions(plan, lineCosts) : [],
  );
}

int _selectionCost(WeddingPlan plan, ExpenseSelection selection, int guests) {
  final option = plan.includedOption(selection);
  return option == null ? 0 : _optionCost(option, guests);
}

int _optionCost(ServiceOption option, int guests) {
  if (option.isNone) return 0;
  switch (option.unit) {
    case PriceUnit.fixed:
      return option.price;
    case PriceUnit.guest:
    case PriceUnit.serving:
      return option.price * guests;
    case PriceUnit.table:
      return option.price + option.tableRate * tablesForGuests(guests);
  }
}

int _totalAtGuestCount(WeddingPlan plan, int guests) {
  var total = 0;
  for (final selection in plan.selections) {
    total += _selectionCost(plan, selection, guests);
  }
  return total;
}

int? _affordableGuests(WeddingPlan plan) {
  final firstGuestCost = _totalAtGuestCount(plan, 1);
  if (firstGuestCost > plan.budget) return 0;

  // Catalog rates are nonnegative, so equal endpoint costs mean there is
  // no guest-dependent charge within the planning range.
  if (firstGuestCost == _totalAtGuestCount(plan, _planningGuestLimit)) {
    return null;
  }

  final limit = plan.venueCapacity ?? _planningGuestLimit;
  for (var guests = 2; guests <= limit; guests++) {
    if (_totalAtGuestCount(plan, guests) > plan.budget) return guests - 1;
  }
  return limit;
}

List<SavingsSuggestion> _suggestions(WeddingPlan plan, List<int> lineCosts) {
  final suggestions = <SavingsSuggestion>[];
  for (var i = 0; i < plan.selections.length; i++) {
    final selection = plan.selections[i];
    if (plan.includedOption(selection) == null) continue;

    for (final alternative in selection.category.options) {
      if (!plan.fitsGuestCount(alternative)) continue;

      final savings = lineCosts[i] - _optionCost(alternative, plan.guests);
      if (savings > 0) {
        suggestions.add(SavingsSuggestion(
          selection.category.name,
          alternative.name,
          savings,
        ));
      }
    }
  }

  suggestions.sort((a, b) => b.savings.compareTo(a.savings));
  return suggestions.length > 3 ? suggestions.sublist(0, 3) : suggestions;
}
