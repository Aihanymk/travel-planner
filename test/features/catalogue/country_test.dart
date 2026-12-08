import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/json_field_exception.dart';
import 'package:travel_planner/features/catalogue/country.dart';

import '../../fixtures/country_json.dart';

Map<String, dynamic> kazakhstan() =>
    jsonDecode(kazakhstanJson) as Map<String, dynamic>;

void main() {
  group('Country.fromJson', () {
    test('parses the nested v5 object', () {
      final c = Country.fromJson(kazakhstan());

      expect(c.code, 'KAZ');
      expect(c.names.official, 'Republic of Kazakhstan');
      expect(c.capital, 'Astana');
      expect(c.languages, ['Kazakh', 'Russian']);
      expect(c.currencies.single.code, 'KZT');
      expect(c.areaKm2, isA<double>());
      expect(c.lat, 48.0);
    });

    test('population as a string throws, naming the field', () {
      final json = kazakhstan()..['population'] = '20 million';

      expect(
        () => Country.fromJson(json),
        throwsA(
          isA<JsonFieldException>().having(
            (e) => e.field,
            'field',
            'population',
          ),
        ),
      );
    });

    test('toJson → fromJson round-trips', () {
      final c = Country.fromJson(kazakhstan());

      final again = Country.fromJson(c.toJson());

      expect(again.toJson(), c.toJson());
    });

    test('density is derived in the model', () {
      final c = Country.fromJson(kazakhstan());

      expect(c.density, closeTo(7.56, 0.01));
    });
  });
}
