import '../../core/api/api_exception.dart';
import 'countries_repository.dart';
import 'country.dart';

/// Four countries in the same JSON shape as REST Countries v5.
/// Deterministic; [fail] makes every call throw NoConnectionException.
class FakeCountriesRepository implements CountriesRepository {
  FakeCountriesRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  static final List<Map<String, dynamic>> seed = [
    _country(
      'KAZ',
      'Kazakhstan',
      'Republic of Kazakhstan',
      'Asia',
      'Central Asia',
      'Astana',
      20592571,
      2724900,
      48,
      68,
      '🇰🇿',
      'Kazakh',
      'KZT',
      'Kazakhstani tenge',
      '₸',
    ),
    _country(
      'JPN',
      'Japan',
      'Japan',
      'Asia',
      'Eastern Asia',
      'Tokyo',
      123210000,
      377930,
      36,
      138,
      '🇯🇵',
      'Japanese',
      'JPY',
      'Japanese yen',
      '¥',
    ),
    _country(
      'FRA',
      'France',
      'French Republic',
      'Europe',
      'Western Europe',
      'Paris',
      68400000,
      551695,
      46,
      2,
      '🇫🇷',
      'French',
      'EUR',
      'Euro',
      '€',
    ),
    _country(
      'KEN',
      'Kenya',
      'Republic of Kenya',
      'Africa',
      'Eastern Africa',
      'Nairobi',
      55100000,
      580367,
      1,
      38,
      '🇰🇪',
      'Swahili',
      'KES',
      'Kenyan shilling',
      'Sh',
    ),
  ];

  static Map<String, dynamic> _country(
    String code,
    String common,
    String official,
    String region,
    String subregion,
    String capital,
    int population,
    int areaKm2,
    num lat,
    num lng,
    String emoji,
    String language,
    String currencyCode,
    String currencyName,
    String symbol,
  ) => {
    'codes': {'alpha_3': code},
    'names': {'common': common, 'official': official},
    'region': region,
    'subregion': subregion,
    'capitals': [
      {'name': capital},
    ],
    'population': population,
    'area': {'kilometers': areaKm2},
    'flag': {'emoji': emoji},
    'languages': [
      {'name': language},
    ],
    'currencies': [
      {'code': currencyCode, 'name': currencyName, 'symbol': symbol},
    ],
    'coordinates': {'lat': lat, 'lng': lng},
    'links': {
      'google_maps': 'https://www.google.com/maps/search/$common',
      'wikipedia': 'https://en.wikipedia.org/wiki/$common',
    },
  };

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    await _wait();
    final q = query.toLowerCase();
    final items = [
      for (final json in seed)
        if ((region == null || json['region'] == region) &&
            (q.isEmpty ||
                (json['names'] as Map<String, dynamic>)['common']
                    .toString()
                    .toLowerCase()
                    .contains(q)))
          Country.fromJson(json),
    ];
    return (items: items, fromCache: false);
  }

  @override
  Future<Country> getByCode(String code) async {
    await _wait();
    for (final json in seed) {
      final country = Country.fromJson(json);
      if (country.code == code) return country;
    }
    throw const NotFoundException();
  }
}
