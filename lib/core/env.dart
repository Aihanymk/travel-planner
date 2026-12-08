/// The only file that reads --dart-define values.
abstract final class Env {
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');

  static const useFakes = bool.fromEnvironment('USE_FAKES');

  static const countriesHost = String.fromEnvironment(
    'COUNTRIES_HOST',
    defaultValue: 'api.restcountries.com',
  );

  static const countriesKey = String.fromEnvironment('COUNTRIES_KEY');

  static const tripsHost = String.fromEnvironment('TRIPS_HOST');

  static const tripsPath = String.fromEnvironment(
    'TRIPS_PATH',
    defaultValue: '/api/v1',
  );

  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );
}
