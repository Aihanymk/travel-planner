import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/fake_trips_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_status.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

Trip draft() => Trip(
  countryCode: 'FRA',
  countryName: 'France',
  startDate: DateTime(2027, 6, 1),
  endDate: DateTime(2027, 6, 8),
  budget: 1200,
  rating: 4,
  status: TripStatus.planned,
);

void main() {
  group('TripsModel', () {
    test('items come from the repository', () async {
      final model = TripsModel(FakeTripsRepository());

      await model.load();

      expect(model.count, 2);
      expect(model.error, isNull);
    });

    test('NoConnection sets the error', () async {
      final model = TripsModel(FakeTripsRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });

    test(
      'a new trip is added as the server returned it, with its id',
      () async {
        final model = TripsModel(FakeTripsRepository());
        await model.load();

        final saved = await model.save(draft());

        expect(saved.id, isNotNull);
        expect(model.items.last.id, saved.id);
        expect(model.count, 3);
      },
    );

    test('delete removes the trip only after the server said yes', () async {
      final model = TripsModel(FakeTripsRepository());
      await model.load();
      final first = model.items.first;

      await model.delete(first);

      expect(model.items.any((t) => t.id == first.id), isFalse);
      expect(model.isDeleting(first.id ?? ''), isFalse);
    });
  });
}
