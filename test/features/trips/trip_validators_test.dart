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
}
