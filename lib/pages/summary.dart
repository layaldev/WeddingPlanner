import 'package:flutter/material.dart';

import '../models/wedding_estimate.dart';
import '../models/wedding_plan.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key, required this.plan});

  final WeddingPlan plan;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start a new plan?'),
        content: const Text(
            'This clears the wedding details and selected services.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset plan'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      plan.reset();
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estimate = estimateWedding(plan);
    final venue = plan.includedOption(plan.venue);
    final capacity = plan.venueCapacity;
    final hasServices = plan.selections
        .any((selection) => plan.includedOption(selection) != null);
    return Scaffold(
      appBar: AppBar(title: const Text('Wedding Summary')),
      body: PlannerBody(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${plan.brideName} & ${plan.groomName}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              BudgetTotals(
                budget: plan.budget,
                estimate: estimate,
                prominent: true,
              ),
              const SizedBox(height: 12),
              PlannerCard(
                child: Column(
                  children: [
                    if (plan.date != null)
                      InfoRow('Wedding date', formatDate(plan.date!)),
                    InfoRow('Guests', '${plan.guests}'),
                    InfoRow('Venue', venue?.name ?? 'Not selected'),
                    if (capacity != null)
                      InfoRow('Example venue capacity', '$capacity guests'),
                    if (plan.venueOverCapacity)
                      const Text(
                        'The previous venue cannot seat this guest count and is excluded.',
                        style: TextStyle(
                            color: AppColors.redInk,
                            fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Selected services',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              const Text('Prices and venue capacities are planning estimates.'),
              const SizedBox(height: 8),
              PlannerCard(
                child: hasServices
                    ? Column(
                        children: [
                          for (var i = 0; i < plan.selections.length; i++)
                            if (plan.includedOption(plan.selections[i]) != null)
                              _selectedService(i, estimate),
                        ],
                      )
                    : const Text('No services selected.'),
              ),
              if (hasServices) ...[
                const SizedBox(height: 12),
                PlannerCard(child: _affordableGuests(estimate, capacity)),
              ] else ...[
                const SizedBox(height: 12),
                const Text('Select services to estimate affordable guests.'),
              ],
              if (estimate.isOverBudget) ...[
                const SizedBox(height: 20),
                Text('Potential savings',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                if (estimate.suggestions.isEmpty)
                  const Text(
                      'There are no lower-priced alternatives for these selections.'),
                for (final suggestion in estimate.suggestions)
                  InfoRow(
                    '${suggestion.category} · ${suggestion.alternative}',
                    'Save ${money(suggestion.savings.toDouble())}',
                  ),
              ],
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Edit selections',
                cream: true,
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => _confirmReset(context),
                child: const Text('Start a new plan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _selectedService(int index, WeddingEstimate estimate) {
    final selection = plan.selections[index];
    final option = selection.option!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(expenseIcon(selection.category),
              size: 20, color: AppColors.greenInk),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(selection.category.name,
                    money(estimate.lineCosts[index].toDouble()),
                    bold: true),
                Text(
                  '${option.name} · ${optionPriceLabel(option)}',
                  style: const TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _affordableGuests(WeddingEstimate estimate, int? capacity) {
    final guests = estimate.affordableGuests;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Affordable guest estimate',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        if (guests == 0)
          const Text(
              'This budget cannot cover one guest with the current selections.')
        else if (guests == null)
          Text(
            capacity == null
                ? 'The selected costs do not change with guest count.'
                : 'Costs do not change with guest count. Example venue capacity is $capacity.',
          )
        else
          Text(
            'Up to $guests guests with the same packages. '
            '${capacity == null ? 'Planning limit: 1,000 guests.' : 'Example venue capacity: $capacity guests.'}',
          ),
      ],
    );
  }
}
