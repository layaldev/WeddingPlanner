import 'package:flutter/material.dart';
import '../models/wedding_plan.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'budget.dart';

/// Page 2: names, date, guests, location (dropdown) and style (radio).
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

  DateTime? _pickedDate;
  late String _location;
  late WeddingStyle _style;

  @override
  void initState() {
    super.initState();
    final p = widget.plan;
    _bride = TextEditingController(text: p.brideName);
    _groom = TextEditingController(text: p.groomName);
    _guests = TextEditingController(text: p.guests > 0 ? '${p.guests}' : '');
    _pickedDate = p.date;
    _date = TextEditingController(
        text: p.date == null ? '' : formatDate(p.date!));
    _location = p.location;
    _style = p.style;
  }

  @override
  void dispose() {
    _bride.dispose();
    _groom.dispose();
    _guests.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final result = await showDatePicker(
      context: context,
      initialDate: _pickedDate ?? now.add(const Duration(days: 180)),
      firstDate: now,
      lastDate: DateTime(now.year + 10),
    );
    if (result != null) {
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
    p.guests = int.parse(_guests.text.trim());
    p.location = _location;
    p.style = _style;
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
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const FieldLabel("Bride's name"),
              TextFormField(
                controller: _bride,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: "Enter bride's name"),
                validator: (v) => _required(v, "the bride's name"),
              ),
              const FieldLabel("Groom's name"),
              TextFormField(
                controller: _groom,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: "Enter groom's name"),
                validator: (v) => _required(v, "the groom's name"),
              ),
              const FieldLabel('Wedding date'),
              TextFormField(
                controller: _date,
                readOnly: true,
                onTap: _chooseDate,
                decoration: const InputDecoration(
                  hintText: 'DD / MM / YYYY',
                  suffixIcon: Icon(Icons.calendar_month),
                ),
                validator: (v) => _required(v, 'the wedding date'),
              ),
              const FieldLabel('Number of guests'),
              TextFormField(
                controller: _guests,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Enter number'),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n <= 0) return 'Enter a valid number of guests';
                  return null;
                },
              ),
              const FieldLabel('Wedding location'),
              DropdownButtonFormField<String>(
                value: _location,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: AppColors.cream,
                ),
                items: WeddingPlan.locations
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (v) => setState(() => _location = v ?? _location),
              ),
              const FieldLabel('Wedding style'),
              for (final s in WeddingStyle.values)
                RadioListTile<WeddingStyle>(
                  value: s,
                  groupValue: _style,
                  title: Text(s.label),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.ink,
                  onChanged: (v) => setState(() => _style = v ?? _style),
                ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Next', onPressed: _next),
            ],
          ),
        ),
      ),
    );
  }
}
