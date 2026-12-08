import 'country.dart';

typedef CountriesResult = ({List<Country> items, bool fromCache});

abstract interface class CountriesRepository {
  /// Searches through the API's own query; an empty [query] lists countries.
  Future<CountriesResult> search({String query = '', String? region});

  Future<Country> getByCode(String code);
}
