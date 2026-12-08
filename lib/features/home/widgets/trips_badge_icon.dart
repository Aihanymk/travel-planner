import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../trips/trips_model.dart';

class TripsBadgeIcon extends StatelessWidget {
  const TripsBadgeIcon({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    // select, not watch: this small badge rebuilds only when the number of
    // trips changes, not on every loading/error/deleting notification.
    final count = context.select((TripsModel m) => m.count);
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(selected ? Icons.luggage : Icons.luggage_outlined),
    );
  }
}
