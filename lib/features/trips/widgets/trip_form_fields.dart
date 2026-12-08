import 'package:flutter/material.dart';

import '../trip_status.dart';
import '../trip_validators.dart';
import 'date_field.dart';
import 'trip_choice_fields.dart';

/// The fields of the trip form. Controllers and values are owned by the
/// form's State; this widget only lays them out.
class TripFormFields extends StatelessWidget {
  const TripFormFields({
    super.key,
    required this.country,
    required this.countryLocked,
    required this.budget,
    required this.notes,
    required this.start,
    required this.end,
    required this.rating,
    required this.status,
    required this.onStart,
    required this.onEnd,
    required this.onRating,
    required this.onStatus,
    required this.onDone,
  });

  final TextEditingController country;
  final bool countryLocked;
  final TextEditingController budget;
  final TextEditingController notes;
  final DateTime? start;
  final DateTime? end;
  final int rating;
  final TripStatus status;
  final ValueChanged<DateTime> onStart;
  final ValueChanged<DateTime> onEnd;
  final ValueChanged<int> onRating;
  final ValueChanged<TripStatus> onStatus;
  final VoidCallback onDone;

  static void _unfocus(BuildContext context) =>
      FocusScope.of(context).unfocus();

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: country,
          readOnly: countryLocked,
          decoration: const InputDecoration(labelText: 'Country'),
          textInputAction: TextInputAction.next,
          onTapOutside: (_) => _unfocus(context),
          validator: validateCountryName,
        ),
        gap,
        DateField(
          label: 'Start date',
          value: start,
          onPicked: onStart,
          validator: validateRequiredDate,
        ),
        gap,
        DateField(
          label: 'End date',
          value: end,
          onPicked: onEnd,
          validator: validateRequiredDate,
        ),
        gap,
        TextFormField(
          controller: budget,
          decoration: const InputDecoration(labelText: 'Budget, USD'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          onTapOutside: (_) => _unfocus(context),
          validator: validateBudget,
        ),
        gap,
        TripChoiceFields(
          rating: rating,
          status: status,
          onRating: onRating,
          onStatus: onStatus,
        ),
        gap,
        TextFormField(
          controller: notes,
          decoration: const InputDecoration(labelText: 'Notes (optional)'),
          maxLines: 3,
          textInputAction: TextInputAction.done,
          onTapOutside: (_) => _unfocus(context),
          onFieldSubmitted: (_) => onDone(),
        ),
      ],
    );
  }
}
