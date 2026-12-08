import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/json_field_exception.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_phase.dart';
import 'package:travel_planner/features/trips/trip_status.dart';

import '../../fixtures/trip_json.dart';

void main() {
  group('Trip.fromJson', () {
    test('parses a MockAPI object; an int budget becomes a double', () {
      final t = Trip.fromJson(tripJson());

      expect(t.id, '7');
      expect(t.budget, 2500.0);
      expect(t.notes, isNull);
      expect(t.status, TripStatus.booked);
      expect(t.startDate, DateTime(2027, 4, 1));
    });

    test('budget as text throws, naming the field', () {
      final json = tripJson()..['budget'] = 'a lot';

      expect(
        () => Trip.fromJson(json),
        throwsA(
          isA<JsonFieldException>().having((e) => e.field, 'field', 'budget'),
        ),
      );
    });

    test('toJson → fromJson round-trips', () {
      final t = Trip.fromJson(tripJson());

      expect(Trip.fromJson(t.toJson()).toJson(), t.toJson());
    });
  });

  group('Trip derived values', () {
    test('nights and phase', () {
      final t = Trip.fromJson(tripJson());

      expect(t.nights, 9);
      expect(t.phaseOn(DateTime(2027, 3, 1)), TripPhase.upcoming);
      expect(t.phaseOn(DateTime(2027, 4, 5, 15)), TripPhase.ongoing);
      expect(t.phaseOn(DateTime(2027, 5, 1)), TripPhase.past);
    });
  });
}
