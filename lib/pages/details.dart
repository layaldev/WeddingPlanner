import 'package:flutter/material.dart';
import '../models/wedding_plan.dart';
import '../widgets/common.dart';
import 'budget.dart';

/// Validates the wedding details before opening the budget planner.
class DetailsPage extends StatefulWidget {
  const DetailsPage({super.key, required this.plan});
  final WeddingPlan plan;

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _bride;
  late final TextEditingController _groom;
  late final TextEditingController _guests;
  late final TextEditingController _date;
  late final TextEditingController _budget;

  DateTime? _pickedDate;

  @override
  void initState() {
    super.initState();
    final p = widget.plan;
    _bride = TextEditingController(text: p.brideName);
    _groom = TextEditingController(text: p.groomName);
    _guests = TextEditingController(text: p.guests > 0 ? '${p.guests}' : '');
    _budget = TextEditingController(text: p.hasDetails ? '${p.budget}' : '');
    _pickedDate = p.date;
    _date =
        TextEditingController(text: p.date == null ? '' : formatDate(p.date!));
  }

  @override
  void dispose() {
    _bride.dispose();
    _groom.dispose();
    _guests.dispose();
    _date.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final pickedDate = _pickedDate;
    final result = await showDatePicker(
      context: context,
      initialDate:
          pickedDate == null || pickedDate.isBefore(today) ? today : pickedDate,
      firstDate: today,
      lastDate: DateTime(today.year + 10),
    );
    if (mounted && result != null) {
      setState(() {
        _pickedDate = result;
        _date.text = formatDate(result);
      });
    }
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    final p = widget.plan;
    p.brideName = _bride.text.trim();
    p.groomName = _groom.text.trim();
    p.date = _pickedDate;
    p.guests = int.parse(_guests.text.trim(), radix: 10);
    p.revalidateVenue();
    p.budget = double.parse(_budget.text.trim());
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BudgetPage(plan: p)),
    );
  }

  String? _required(String? v, String what) =>
      (v == null || v.trim().isEmpty) ? 'Please enter $what' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wedding Details')),
      body: PlannerBody(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const FieldLabel("Bride's name"),
                TextFormField(
                  controller: _bride,
                  textCapitalization: TextCapitalization.words,
                  decoration:
                      const InputDecoration(hintText: "Enter bride's name"),
                  validator: (v) => _required(v, "the bride's name"),
                ),
                const FieldLabel("Groom's name"),
                TextFormField(
                  controller: _groom,
                  textCapitalization: TextCapitalization.words,
                  decoration:
                      const InputDecoration(hintText: "Enter groom's name"),
                  validator: (v) => _required(v, "the groom's name"),
                ),
                const FieldLabel('Wedding date'),
                TextFormField(
                  controller: _date,
                  readOnly: true,
                  onTap: _chooseDate,
                  decoration: const InputDecoration(
                    hintText: 'Choose a date',
                    suffixIcon: Icon(Icons.calendar_month),
                  ),
                  validator: (_) {
                    final date = _pickedDate;
                    if (date == null) return 'Choose the wedding date';
                    if (date.isBefore(DateUtils.dateOnly(DateTime.now()))) {
                      return 'Choose today or a future date';
                    }
                    return null;
                  },
                ),
                const FieldLabel('Number of guests'),
                TextFormField(
                  controller: _guests,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Enter number'),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim(), radix: 10);
                    if (n == null || n < 1 || n > 1000) {
                      return 'Enter a whole number from 1 to 1,000';
                    }
                    return null;
                  },
                ),
                const FieldLabel('Available budget (USD)'),
                TextFormField(
                  controller: _budget,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    prefixText: '\$ ',
                    hintText: '0.00',
                  ),
                  validator: (v) {
                    final text = (v ?? '').trim();
                    final amount = double.tryParse(text);
                    if (amount == null || !amount.isFinite || amount <= 0) {
                      return 'Enter a budget greater than zero';
                    }
                    if (!RegExp(r'^(\d+(\.\d{1,2})?|\.\d{1,2})$')
                        .hasMatch(text)) {
                      return 'Enter dollars with up to two decimal places';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: 'Next', onPressed: _next),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
