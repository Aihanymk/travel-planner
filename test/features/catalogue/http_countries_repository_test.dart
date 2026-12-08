import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/country.dart';
import 'package:travel_planner/features/catalogue/http_countries_repository.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/memory_countries_cache.dart';
import '../../fixtures/country_json.dart';

HttpCountriesRepository repoWith(
  MockClientHandler handler, [
  MemoryCountriesCache? cache,
]) => HttpCountriesRepository(
  ApiClient(
    MockClient(handler),
    host: 'api.restcountries.com',
    store: FakeSecureStore(),
    sendToken: false,
  ),
  cache ?? MemoryCountriesCache(),
);

http.Response jsonResponse(String body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(body), status);

void main() {
  group('HttpCountriesRepository', () {
    test('reads data.objects and saves the full list to the cache', () async {
      final cache = MemoryCountriesCache();
      final repo = repoWith(
        (_) async => jsonResponse(countriesPage(kazakhstanJson)),
        cache,
      );

      final result = await repo.search();

      expect(result.items.single.name, 'Kazakhstan');
      expect(result.fromCache, isFalse);
      expect(cache.saved, hasLength(1));
    });

    test(
      'a broken field → BadResponseException naming resource and field',
      () async {
        final broken = kazakhstanJson.replaceFirst(
          '"population": 20592571',
          '"population": "many"',
        );
        final repo = repoWith((_) async => jsonResponse(countriesPage(broken)));

        await expectLater(
          repo.search(),
          throwsA(
            isA<BadResponseException>().having(
              (e) => e.detail,
              'detail',
              allOf(contains('countries'), contains('population')),
            ),
          ),
        );
      },
    );

    test('offline with a cache → the saved list, flagged', () async {
      final saved = Country.fromJson(
        jsonDecode(kazakhstanJson) as Map<String, dynamic>,
      );
      final repo = repoWith(
        (_) async => throw const SocketException('down'),
        MemoryCountriesCache([saved]),
      );

      final result = await repo.search();

      expect(result.fromCache, isTrue);
      expect(result.items.single.code, 'KAZ');
    });

    test('offline without a cache → NoConnectionException', () async {
      final repo = repoWith((_) async => throw const SocketException('down'));

      await expectLater(repo.search(), throwsA(isA<NoConnectionException>()));
    });
  });
}
