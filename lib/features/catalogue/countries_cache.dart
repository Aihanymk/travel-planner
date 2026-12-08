import 'country.dart';

abstract interface class CountriesCache {
  Future<void> save(List<Country> countries);

  /// Null when nothing was saved or the file cannot be read.
  Future<List<Country>?> load();
}
