String? validateCountryName(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Enter a country';
  if (text.length < 2) return 'Too short';
  return null;
}

String? validateBudget(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Enter a budget';
  final number = double.tryParse(text.replaceAll(',', '.'));
  if (number == null) return 'Numbers only';
  if (number < 0) return 'Cannot be negative';
  return null;
}

String? validateRequiredDate(DateTime? value) =>
    value == null ? 'Pick a date' : null;

String? validateEndDate(DateTime? end, DateTime? start) {
  final required = validateRequiredDate(end);
  if (required != null) return required;
  if (start != null && !end!.isAfter(start)) {
    return 'End date must be after the start date';
  }
  return null;
}

double parseBudget(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.')) ?? 0;
