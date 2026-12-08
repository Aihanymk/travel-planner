import '../../core/api/json_fields.dart';
import 'country_flag.dart';
import 'country_names.dart';
import 'currency.dart';

/// One country from REST Countries v5 (`data.objects[i]`).
class Country {
  const Country({
    required this.code,
    required this.names,
    required this.region,
    this.subregion,
    this.capital,
    this.population,
    this.areaKm2,
    this.flag,
    this.languages = const [],
    this.currencies = const [],
    this.lat,
    this.lng,
    this.mapsUrl,
    this.wikipediaUrl,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final area = json.optionalObject('area');
    final coordinates = json.optionalObject('coordinates');
    final links = json.optionalObject('links');
    final flag = json.optionalObject('flag');
    final capitals = json.list('capitals');
    return Country(
      code: json.object('codes').field<String>('alpha_3'),
      names: CountryNames.fromJson(json.object('names')),
      region: json.field<String>('region'),
      subregion: json.optional<String>('subregion'),
      capital: capitals.isEmpty
          ? null
          : (capitals.first as Map<String, dynamic>).optional<String>('name'),
      population: json.optionalInteger('population'),
      areaKm2: area?.optionalNumber('kilometers'),
      flag: flag == null ? null : CountryFlag.fromJson(flag),
      languages: [
        for (final l in json.list('languages'))
          (l as Map<String, dynamic>).field<String>('name'),
      ],
      currencies: [
        for (final c in json.list('currencies'))
          Currency.fromJson(c as Map<String, dynamic>),
      ],
      lat: coordinates?.optionalNumber('lat'),
      lng: coordinates?.optionalNumber('lng'),
      mapsUrl: links?.optional<String>('google_maps'),
      wikipediaUrl: links?.optional<String>('wikipedia'),
    );
  }

  final String code;
  final CountryNames names;
  final String region;
  final String? subregion;
  final String? capital;
  final int? population;
  final double? areaKm2;
  final CountryFlag? flag;
  final List<String> languages;
  final List<Currency> currencies;
  final double? lat;
  final double? lng;
  final String? mapsUrl;
  final String? wikipediaUrl;

  String get name => names.common;

  /// People per km², derived here and never in build().
  double? get density {
    final people = population;
    final area = areaKm2;
    if (people == null || area == null || area == 0) return null;
    return people / area;
  }

  Map<String, dynamic> toJson() => {
    'codes': {'alpha_3': code},
    'names': names.toJson(),
    'region': region,
    'subregion': subregion,
    'capitals': [
      if (capital != null) {'name': capital},
    ],
    'population': population,
    'area': {'kilometers': areaKm2},
    'flag': flag?.toJson(),
    'languages': [
      for (final l in languages) {'name': l},
    ],
    'currencies': [for (final c in currencies) c.toJson()],
    'coordinates': {'lat': lat, 'lng': lng},
    'links': {'google_maps': mapsUrl, 'wikipedia': wikipediaUrl},
  };

  Country copyWith({
    String? code,
    CountryNames? names,
    String? region,
    String? subregion,
    String? capital,
    int? population,
    double? areaKm2,
    CountryFlag? flag,
    List<String>? languages,
    List<Currency>? currencies,
    double? lat,
    double? lng,
    String? mapsUrl,
    String? wikipediaUrl,
  }) => Country(
    code: code ?? this.code,
    names: names ?? this.names,
    region: region ?? this.region,
    subregion: subregion ?? this.subregion,
    capital: capital ?? this.capital,
    population: population ?? this.population,
    areaKm2: areaKm2 ?? this.areaKm2,
    flag: flag ?? this.flag,
    languages: languages ?? this.languages,
    currencies: currencies ?? this.currencies,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    mapsUrl: mapsUrl ?? this.mapsUrl,
    wikipediaUrl: wikipediaUrl ?? this.wikipediaUrl,
  );
}
