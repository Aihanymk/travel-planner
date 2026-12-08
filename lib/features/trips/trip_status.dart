import '../../core/api/json_field_exception.dart';

enum TripStatus {
  planned('Planned'),
  booked('Booked'),
  done('Done');

  const TripStatus(this.label);

  final String label;

  static TripStatus fromName(String name) {
    for (final s in values) {
      if (s.name == name) return s;
    }
    throw JsonFieldException('status', 'planned | booked | done', name);
  }
}
