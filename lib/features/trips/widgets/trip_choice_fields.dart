import 'package:flutter/material.dart';

import '../trip_status.dart';

/// Rating and status: the two dropdowns of the trip form.
class TripChoiceFields extends StatelessWidget {
  const TripChoiceFields({
    super.key,
    required this.rating,
    required this.status,
    required this.onRating,
    required this.onStatus,
  });

  final int rating;
  final TripStatus status;
  final ValueChanged<int> onRating;
  final ValueChanged<TripStatus> onStatus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int>(
          initialValue: rating,
          decoration: const InputDecoration(labelText: 'Rating'),
          items: [
            for (var r = 1; r <= 5; r++)
              DropdownMenuItem(value: r, child: Text('★' * r)),
          ],
          onChanged: (r) {
            if (r != null) onRating(r);
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<TripStatus>(
          initialValue: status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: [
            for (final s in TripStatus.values)
              DropdownMenuItem(value: s, child: Text(s.label)),
          ],
          onChanged: (s) {
            if (s != null) onStatus(s);
          },
        ),
      ],
    );
  }
}
