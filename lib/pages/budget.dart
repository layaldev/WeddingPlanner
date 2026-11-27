import 'package:flutter/material.dart';
import '../models/wedding_plan.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'summary.dart';

/// Page 3: total budget + "Include this expense?" checkboxes.
class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key, required this.plan});
  final WeddingPlan plan;

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  late final TextEditingController _budget;
  late final List<TextEditingController> _amounts;

  WeddingPlan get plan => widget.plan;

  @override
  void initState() {
    super.initState();
    _budget = TextEditingController(text: _plain(plan.budget));
    _amounts = [
      for (final e in plan.expenses) TextEditingController(text: _plain(e.amount)),
    ];
  }

  @override
  void dispose() {
    _budget.dispose();
    for (final c in _amounts) {
      c.dispose();
    }
    super.dispose();
  }

  String _plain(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();

  double _parse(String s) => double.tryParse(s.trim()) ?? 0;

  // Copy typed values into the model and redraw the results box.
  void _recalculate() {
    setState(() {
      plan.budget = _parse(_budget.text);
      for (var i = 0; i < plan.expenses.length; i++) {
        plan.expenses[i].amount = _parse(_amounts[i].text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final over = plan.isOverBudget;
    return Scaffold(
      appBar: AppBar(title: const Text('Budget Planner')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const FieldLabel('Total available budget'),
            TextField(
              controller: _budget,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(prefixText: '\$ '),
              onChanged: (_) => _recalculate(),
            ),
            const FieldLabel('Include this expense?'),
            for (var i = 0; i < plan.expenses.length; i++) _expenseRow(i),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: over ? AppColors.red : AppColors.green,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total expenses: ${money(plan.totalExpenses)}',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: over ? AppColors.redInk : AppColors.greenInk)),
                  const SizedBox(height: 4),
                  Text('Remaining: ${money(plan.remaining)}',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: over ? AppColors.redInk : AppColors.greenInk)),
                ],
              ),
            ),
            if (over) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: AppColors.redInk),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Warning: expenses exceed your budget by '
                        '${money(-plan.remaining)}.',
                        style: const TextStyle(
                            color: AppColors.redInk,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'View Summary',
              onPressed: () {
                _recalculate();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SummaryPage(plan: plan)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _expenseRow(int i) {
    final e = plan.expenses[i];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.only(left: 4, right: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFC5CED6)),
      ),
      child: Row(
        children: [
          Checkbox(
            value: e.included,
            activeColor: AppColors.ink,
            onChanged: (v) {
              e.included = v ?? false;
              _recalculate();
            },
          ),
          Expanded(
            child: Text(
              e.name,
              style: TextStyle(
                fontSize: 15,
                color: e.included ? AppColors.ink : AppColors.muted,
              ),
            ),
          ),
          SizedBox(
            width: 100,
            child: TextField(
              controller: _amounts[i],
              textAlign: TextAlign.right,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: e.included ? AppColors.ink : AppColors.muted,
              ),
              decoration: const InputDecoration(
                prefixText: '\$ ',
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
              onChanged: (_) => _recalculate(),
            ),
          ),
        ],
      ),
    );
  }
}
