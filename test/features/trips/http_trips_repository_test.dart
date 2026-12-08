import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/http_trips_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fixtures/trip_json.dart';

HttpTripsRepository repoWith(MockClientHandler handler) => HttpTripsRepository(
  ApiClient(
    MockClient(handler),
    host: 'x.mockapi.io',
    store: FakeSecureStore(),
  ),
);

void main() {
  group('HttpTripsRepository', () {
    test(
      'create: POST without id, 201 → the server trip with its id',
      () async {
        http.Request? sent;
        final repo = repoWith((request) async {
          sent = request;
          return http.Response(jsonEncode(tripJson()), 201);
        });
        final draft = Trip.fromJson(tripJson()).copyWith();

        final saved = await repo.create(draft);

        expect(sent?.method, 'POST');
        expect(sent?.url.path, '/api/v1/trips');
        expect(sent?.headers['Content-Type'], startsWith('application/json'));
        expect(
          (jsonDecode(sent?.body ?? '{}') as Map).containsKey('id'),
          isFalse,
        );
        expect(saved.id, '7');
      },
    );

    test('create answered with 200 → BadResponseException', () async {
      final repo = repoWith(
        (_) async => http.Response(jsonEncode(tripJson()), 200),
      );

      await expectLater(
        repo.create(Trip.fromJson(tripJson())),
        throwsA(isA<BadResponseException>()),
      );
    });

    test('delete: DELETE /trips/7, 200 is fine', () async {
      http.Request? sent;
      final repo = repoWith((request) async {
        sent = request;
        return http.Response(jsonEncode(tripJson()), 200);
      });

      await repo.delete('7');

      expect(sent?.method, 'DELETE');
      expect(sent?.url.path, '/api/v1/trips/7');
    });

    test('404 on getById → NotFoundException', () async {
      final repo = repoWith((_) async => http.Response('"Not found"', 404));

      await expectLater(repo.getById('99'), throwsA(isA<NotFoundException>()));
    });
  });
}
