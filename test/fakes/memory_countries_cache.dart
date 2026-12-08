import 'package:travel_planner/features/catalogue/countries_cache.dart';
import 'package:travel_planner/features/catalogue/country.dart';

class MemoryCountriesCache implements CountriesCache {
  MemoryCountriesCache([this.saved]);

  List<Country>? saved;

  @override
  Future<void> save(List<Country> countries) async => saved = countries;

  @override
  Future<List<Country>?> load() async => saved;
}
