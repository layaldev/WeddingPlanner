import 'service_catalog.dart';

class ExpenseSelection {
  ExpenseSelection(this.category);

  final ServiceCategory category;
  ServiceOption? option;
  bool included = false;
}

/// All wedding data. It lives in memory only (no database) and is passed
/// from page to page.
class WeddingPlan {
  String brideName = '';
  String groomName = '';
  DateTime? date;
  int guests = 0;

  double budget = 0;

  final selections = [
    for (final category in serviceCatalog) ExpenseSelection(category),
  ];

  bool get hasDetails =>
      brideName.isNotEmpty &&
      groomName.isNotEmpty &&
      date != null &&
      guests > 0 &&
      budget.isFinite &&
      budget > 0;

  ExpenseSelection get venue =>
      selections.firstWhere((selection) => selection.category == venueCategory);

  bool fitsGuestCount(ServiceOption option) {
    final capacity = option.capacity;
    return capacity == null || guests <= capacity;
  }

  ServiceOption? includedOption(ExpenseSelection selection) {
    final option = selection.option;
    if (!selection.included ||
        option == null ||
        option.isNone ||
        !fitsGuestCount(option)) {
      return null;
    }
    return option;
  }

  int? get venueCapacity => includedOption(venue)?.capacity;

  bool get venueOverCapacity {
    final option = venue.option;
    return option != null && !fitsGuestCount(option);
  }

  void revalidateVenue() {
    if (venueOverCapacity) venue.included = false;
  }

  void reset() {
    brideName = '';
    groomName = '';
    date = null;
    guests = 0;
    budget = 0;
    for (final selection in selections) {
      selection.option = null;
      selection.included = false;
    }
  }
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
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// 2027-06-20 -> "20 Jun 2027"
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';
