import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/countries_repository.dart';
import 'package:travel_planner/features/catalogue/country.dart';
import 'package:travel_planner/features/catalogue/fake_countries_repository.dart';

/// A repository whose answers the test releases by hand, in any order.
class ManualCountriesRepository implements CountriesRepository {
  final pending = <String, Completer<CountriesResult>>{};

  @override
  Future<CountriesResult> search({String query = '', String? region}) {
    final c = Completer<CountriesResult>();
    pending[query] = c;
    return c.future;
  }

  @override
  Future<Country> getByCode(String code) => throw UnimplementedError();
}

void main() {
  group('CatalogueModel', () {
    test('items come from the repository', () async {
      final model = CatalogueModel(FakeCountriesRepository());

      await model.load();

      expect(model.items, hasLength(4));
      expect(model.error, isNull);
      expect(model.loading, isFalse);
    });

    test('NoConnection sets the error', () async {
      final model = CatalogueModel(FakeCountriesRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });

    test('region filter goes through the repository', () async {
      final model = CatalogueModel(FakeCountriesRepository());

      await model.setRegion('Europe');

      expect(model.items.map((c) => c.name), ['France']);
    });

    test('a slow old answer never overwrites a newer search', () async {
      final repo = ManualCountriesRepository();
      final model = CatalogueModel(repo);
      final japan = Country.fromJson(FakeCountriesRepository.seed[1]);
      final france = Country.fromJson(FakeCountriesRepository.seed[2]);

      final first = model.search('ja');
      final second = model.search('fr');
      repo.pending['fr']!.complete((items: [france], fromCache: false));
      await second;
      repo.pending['ja']!.complete((items: [japan], fromCache: false));
      await first;

      expect(model.items.single.name, 'France');
      expect(model.query, 'fr');
    });
  });
}
