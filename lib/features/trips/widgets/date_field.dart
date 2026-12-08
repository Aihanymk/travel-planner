import 'package:flutter/material.dart';

/// A read-only field that opens showDatePicker; the value lives in the parent.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onPicked,
    required this.validator,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onPicked;
  final String? Function(DateTime?) validator;

  static String format(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    return TextFormField(
      key: ValueKey(current),
      initialValue: current == null ? '' : format(current),
      readOnly: true,
      onTap: () => _pick(context),
      validator: (_) => validator(value),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today),
      ),
    );
  }
}
