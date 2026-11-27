/// Wedding style choices (radio buttons on the details page).
enum WeddingStyle { simple, classic, luxury }

extension WeddingStyleLabel on WeddingStyle {
  String get label {
    switch (this) {
      case WeddingStyle.simple:
        return 'Simple';
      case WeddingStyle.classic:
        return 'Classic';
      case WeddingStyle.luxury:
        return 'Luxury';
    }
  }
}

/// One budget line, e.g. Venue $5,000. Only included items are summed.
class Expense {
  Expense(this.name, this.amount, {this.included = true});

  final String name;
  double amount;
  bool included;
}

/// All wedding data. It lives in memory only (no database) and is passed
/// from page to page.
class WeddingPlan {
  static const List<String> locations = [
    'Indoor',
    'Outdoor',
    'Beach',
    'Garden',
    'Hotel ballroom',
  ];

  String brideName = '';
  String groomName = '';
  DateTime? date;
  int guests = 0;
  String location = locations.first;
  WeddingStyle style = WeddingStyle.simple;

  double budget = 20000;

  final List<Expense> expenses = [
    Expense('Venue', 5000),
    Expense('Food & catering', 6000),
    Expense('Photography', 2000),
    Expense('Decorations', 2500),
    Expense('Wedding dress', 3000),
    Expense('Other expenses', 1000, included: false),
  ];

  bool get hasDetails => brideName.isNotEmpty || groomName.isNotEmpty;

  /// Sum of only the ticked ("Include this expense?") categories.
  double get totalExpenses =>
      expenses.where((e) => e.included).fold(0.0, (sum, e) => sum + e.amount);

  /// Remaining = Budget - Included expenses.
  double get remaining => budget - totalExpenses;

  bool get isOverBudget => remaining < 0;
}

/// Formats 20000 -> "$20,000" (whole dollars unless cents are present).
String money(double value) {
  final negative = value < 0;
  final abs = value.abs();
  final hasCents = (abs - abs.truncate()).abs() > 0.004;
  var text = hasCents ? abs.toStringAsFixed(2) : abs.round().toString();
  final parts = text.split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
  text = parts.length > 1 ? '$whole.${parts[1]}' : whole;
  return '${negative ? '-' : ''}\$$text';
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// 2027-06-20 -> "20 Jun 2027"
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
