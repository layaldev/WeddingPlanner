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
                'Planning prices in USD. Actual quotes may vary.',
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
    final option = selection.option;
    return PlannerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            title: Text(category.name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            value: selection.active,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            secondary: Icon(expenseIcon(category), color: AppColors.greenInk),
            onChanged: (value) {
              setState(() {
                selection.included = value == true;
                if (selection.included && selection.option.isNone) {
                  selection.option = category.options.first;
                }
              });
            },
          ),
          DropdownMenu<ServiceOption>(
            key: ValueKey(category),
            label: const Text('Package'),
            initialSelection: option,
            expandedInsets: EdgeInsets.zero,
            menuHeight: 300,
            selectOnly: true,
            dropdownMenuEntries: [
              for (final choice in category.options)
                DropdownMenuEntry(
                  value: choice,
                  label: choice.name,
                  labelWidget:
                      Text('${choice.name} · ${optionPriceLabel(choice)}'),
                ),
            ],
            onSelected: (choice) => _select(selection, choice),
          ),
          const SizedBox(height: 8),
          Text(
              selection.active
                  ? optionFormula(option, plan.guests)
                  : optionPriceLabel(option),
              style: const TextStyle(color: AppColors.muted)),
          if (category == venueCategory) ...[
            const SizedBox(height: 4),
            const Text('Rental only. Catering and drinks are separate.'),
          ],
          if (option.unit == PriceUnit.table)
            const Text('Up to 10 guests per table.'),
          if (option.unit == PriceUnit.serving)
            const Text('One serving per guest.'),
          if (!selection.active)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Excluded from estimate'),
            )
          else
            InfoRow('Estimated cost', money(lineCost.toDouble()), bold: true),
        ],
      ),
    );
  }

  void _select(ExpenseSelection selection, ServiceOption? choice) {
    if (choice == null) return;
    setState(() {
      selection.option = choice;
      selection.included = !choice.isNone;
    });
  }
}
