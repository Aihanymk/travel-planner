import 'package:flutter/material.dart';

import '../trip.dart';
import 'date_field.dart';

class TripTile extends StatelessWidget {
  const TripTile({
    super.key,
    required this.trip,
    required this.deleting,
    required this.onEdit,
    required this.onDelete,
  });

  final Trip trip;
  final bool deleting;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final phase = trip.phaseOn(DateTime.now());
    return ListTile(
      title: Text(trip.countryName),
      subtitle: Text(
        '${DateField.format(trip.startDate)} → ${DateField.format(trip.endDate)}'
        ' · ${trip.nights} nights · ${phase.label}\n'
        '${trip.status.label} · ${'★' * trip.rating} · ${trip.budget.round()} \$',
      ),
      isThreeLine: true,
      onTap: onEdit,
      trailing: deleting
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else {
                  onDelete();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
    );
  }
}
