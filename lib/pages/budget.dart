import 'package:flutter/material.dart';

import '../models/service_catalog.dart';
import '../models/wedding_estimate.dart';
import '../models/wedding_plan.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'summary.dart';

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key, required this.plan});

  final WeddingPlan plan;

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  WeddingPlan get plan => widget.plan;

  void _showSummary() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SummaryPage(plan: plan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estimate = estimateWedding(plan);

    return Scaffold(
      appBar: AppBar(title: const Text('Budget Planner')),
      body: PlannerBody(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Choose your services',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              const Text(
                'Prices in USD and seated venue capacities are estimates.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < plan.selections.length; i++) ...[
                _serviceCard(plan.selections[i], estimate.lineCosts[i]),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: PlannerBody(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BudgetTotals(budget: plan.budget, estimate: estimate),
              const SizedBox(height: 8),
              PrimaryButton(label: 'View Summary', onPressed: _showSummary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _serviceCard(ExpenseSelection selection, int lineCost) {
    final category = selection.category;
    final previousOption = selection.option;
    final option = previousOption != null && plan.fitsGuestCount(previousOption)
        ? previousOption
        : null;
    final capacity = option?.capacity;
    final included = plan.includedOption(selection) != null;
    return PlannerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            title: Text(category.name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            value: included,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            secondary: Icon(expenseIcon(category), color: AppColors.greenInk),
            onChanged: option == null || option.isNone
                ? null
                : (value) => setState(() => selection.included = value == true),
          ),
          _packageMenu(selection, option),
          if (option != null) ...[
            const SizedBox(height: 8),
            Text(
                included
                    ? optionFormula(option, plan.guests)
                    : optionPriceLabel(option),
                style: const TextStyle(color: AppColors.muted)),
          ],
          if (category == venueCategory) ...[
            const SizedBox(height: 8),
            const Text('Rental only. Catering and drinks are separate.'),
            if (capacity != null)
              Text('Up to $capacity seated guests (estimate).'),
            if (previousOption != null && option == null)
              Text(
                '${previousOption.name} cannot seat ${plan.guests} guests and is excluded.',
                style: const TextStyle(color: AppColors.redInk),
              ),
            if (category.options
                .every((choice) => !plan.fitsGuestCount(choice)))
              const Text(
                'No listed venue fits. Reduce the guest count or arrange a venue separately.',
                style: TextStyle(color: AppColors.redInk),
              ),
          ],
          if (option?.unit == PriceUnit.table)
            const Text('Up to 10 guests per table.'),
          if (option?.unit == PriceUnit.serving)
            const Text('One serving per guest.'),
          if (included)
            InfoRow('Estimated cost', money(lineCost.toDouble()), bold: true)
          else if (option != null)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Excluded from estimate'),
            ),
        ],
      ),
    );
  }

  Widget _packageMenu(ExpenseSelection selection, ServiceOption? option) {
    final category = selection.category;
    return LayoutBuilder(
      builder: (context, constraints) => DropdownMenu<ServiceOption>(
        key: ValueKey(category.name),
        hintText: 'Select package',
        initialSelection: option,
        width: constraints.maxWidth,
        menuHeight: 300,
        selectOnly: true,
        dropdownMenuEntries: [
          for (final choice in category.options)
            DropdownMenuEntry(
              value: choice,
              label: choice.name,
              enabled: plan.fitsGuestCount(choice),
              labelWidget: Text(_packageLabel(choice)),
            ),
        ],
        onSelected: (choice) => _select(selection, choice),
      ),
    );
  }

  String _packageLabel(ServiceOption option) {
    final price = optionPriceLabel(option);
    final capacity = option.capacity;
    if (capacity == null) return '${option.name} · $price';
    final availability = plan.fitsGuestCount(option)
        ? ''
        : '\nUnavailable for ${plan.guests} guests';
    return '${option.name} · $price\nUp to $capacity seated guests$availability';
  }

  void _select(ExpenseSelection selection, ServiceOption? choice) {
    if (choice == null || !plan.fitsGuestCount(choice)) return;
    setState(() {
      selection.option = choice;
      selection.included = !choice.isNone;
    });
  }
}
