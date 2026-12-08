import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip_validators.dart';

void main() {
  group('validateBudget', () {
    test(
      'empty is required',
      () => expect(validateBudget(''), 'Enter a budget'),
    );

    test(
      'text is rejected',
      () => expect(validateBudget('abc'), 'Numbers only'),
    );

    test('negative is rejected', () {
      expect(validateBudget('-5'), 'Cannot be negative');
    });

    test('a comma decimal is accepted', () {
      expect(validateBudget('12,5'), isNull);
      expect(parseBudget('12,5'), 12.5);
    });
  });

  group('validateEndDate', () {
    final start = DateTime(2027, 4, 1);

    test('empty is required', () {
      expect(validateEndDate(null, start), 'Pick a date');
    });

    test('before the start is rejected', () {
      expect(
        validateEndDate(DateTime(2027, 3, 30), start),
        'End date must be after the start date',
      );
    });

    test('the same day is rejected: a trip has at least one night', () {
      expect(
        validateEndDate(DateTime(2027, 4, 1), start),
        'End date must be after the start date',
      );
    });

    test('a later day is accepted', () {
      expect(validateEndDate(DateTime(2027, 4, 2), start), isNull);
    });

    test('without a start only "required" is checked', () {
      expect(validateEndDate(DateTime(2027, 4, 2), null), isNull);
    });
  });
}
