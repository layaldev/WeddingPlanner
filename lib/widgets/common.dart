import 'package:flutter/material.dart';
import '../models/service_catalog.dart';
import '../models/wedding_estimate.dart';
import '../models/wedding_plan.dart';
import '../theme.dart';

class PlannerBody extends StatelessWidget {
  const PlannerBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: child,
          ),
        ),
      );
}

class PlannerCard extends StatelessWidget {
  const PlannerCard(
      {super.key, required this.child, this.color = Colors.white});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
        color: color,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Color(0xFFDADCCF)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      );
}

/// Big rounded button used on every page.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.cream = false,
  });

  final String label;
  final VoidCallback onPressed;

  /// Champagne style for the main action, sage style otherwise.
  final bool cream;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: cream ? AppColors.cream : AppColors.header,
          foregroundColor: AppColors.ink,
          minimumSize: const Size(0, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Small label shown above an input.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
            fontSize: 13,
          ),
        ),
      );
}

/// One "label ........ value" row (used in the summary).
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 15,
      color: AppColors.ink,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              style: style.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

class BudgetTotals extends StatelessWidget {
  const BudgetTotals({
    super.key,
    required this.budget,
    required this.estimate,
    this.prominent = false,
  });

  final double budget;
  final WeddingEstimate estimate;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final remaining = estimate.remaining;
    final overBudget = estimate.isOverBudget;
    final balanceLabel = overBudget
        ? 'Over budget by'
        : remaining == 0
            ? 'Exactly on budget'
            : 'Remaining budget';
    final balance = money(overBudget ? estimate.overBudgetAmount : remaining);
    return PlannerCard(
      color: overBudget ? AppColors.red : AppColors.green,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (prominent) ...[
            Text(balanceLabel, style: Theme.of(context).textTheme.titleMedium),
            Text(
              balance,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: overBudget ? AppColors.redInk : AppColors.greenInk,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 6),
          ],
          InfoRow('Available budget', money(budget), bold: true),
          InfoRow('Estimated expenses', money(estimate.total.toDouble())),
          if (!prominent) InfoRow(balanceLabel, balance, bold: true),
        ],
      ),
    );
  }
}

IconData expenseIcon(ServiceCategory category) {
  const icons = {
    'Venue': Icons.location_on_outlined,
    'Catering': Icons.restaurant_outlined,
    'Drinks': Icons.local_bar_outlined,
    'Wedding cake': Icons.cake_outlined,
    'Decorations': Icons.local_florist_outlined,
    'Photography and videography': Icons.photo_camera_outlined,
    'Entertainment': Icons.music_note_outlined,
    'Zaffe': Icons.groups_outlined,
    'Wedding dress': Icons.checkroom_outlined,
    "Groom's suit": Icons.dry_cleaning_outlined,
    'Wedding favors': Icons.card_giftcard_outlined,
    'Hair and makeup': Icons.brush_outlined,
  };
  return icons[category.name] ?? Icons.checklist;
}

/// Describes the quantity and rate. The subtotal comes from WeddingEstimate.
String optionFormula(ServiceOption option, int guests) {
  final price = money(option.price.toDouble());
  switch (option.unit) {
    case PriceUnit.fixed:
      return '$price fixed package';
    case PriceUnit.guest:
      return '$guests guests × $price per guest';
    case PriceUnit.serving:
      return '$guests servings × $price per serving';
    case PriceUnit.table:
      final tables = tablesForGuests(guests);
      final rate = money(option.tableRate.toDouble());
      return '$price setup + $tables tables × $rate per table';
  }
}

String optionPriceLabel(ServiceOption option) {
  if (option.isNone) return money(0);
  final price = money(option.price.toDouble());
  switch (option.unit) {
    case PriceUnit.fixed:
      return price;
    case PriceUnit.guest:
      return '$price / guest';
    case PriceUnit.serving:
      return '$price / serving';
    case PriceUnit.table:
      return '$price + ${money(option.tableRate.toDouble())} / table';
  }
}
