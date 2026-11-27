import 'package:flutter/material.dart';
import '../models/wedding_plan.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Page 4: shows everything entered on the previous pages.
class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key, required this.plan});
  final WeddingPlan plan;

  @override
  Widget build(BuildContext context) {
    final over = plan.isOverBudget;
    const notSet = 'Not entered yet';
    return Scaffold(
      appBar: AppBar(title: const Text('Final Summary')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Wedding information',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.ink)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFC5CED6)),
              ),
              child: Column(
                children: [
                  InfoRow('Bride', plan.brideName.isEmpty ? notSet : plan.brideName),
                  InfoRow('Groom', plan.groomName.isEmpty ? notSet : plan.groomName),
                  InfoRow('Date', plan.date == null ? notSet : formatDate(plan.date!)),
                  InfoRow('Location', plan.location),
                  InfoRow('Style', plan.style.label),
                  InfoRow('Guests', plan.guests > 0 ? '${plan.guests}' : notSet),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('Budget',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.ink)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFC5CED6)),
              ),
              child: Column(
                children: [
                  for (final e in plan.expenses.where((e) => e.included))
                    InfoRow(e.name, money(e.amount)),
                  if (!plan.expenses.any((e) => e.included))
                    const InfoRow('Expenses', 'None selected'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  InfoRow('Total budget', money(plan.budget), bold: true),
                  InfoRow('Total expenses', money(plan.totalExpenses), bold: true),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              decoration: BoxDecoration(
                color: over ? AppColors.red : AppColors.green,
                borderRadius: BorderRadius.circular(10),
              ),
              child: InfoRow(
                over ? 'Over budget by' : 'Remaining budget',
                money(over ? -plan.remaining : plan.remaining),
                bold: true,
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Back to Home',
              cream: true,
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ],
        ),
      ),
    );
  }
}
