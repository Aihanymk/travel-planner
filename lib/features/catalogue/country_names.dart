import '../../core/api/json_fields.dart';

class CountryNames {
  const CountryNames({required this.common, required this.official});

  factory CountryNames.fromJson(Map<String, dynamic> json) => CountryNames(
    common: json.field<String>('common'),
    official: json.field<String>('official'),
  );

  final String common;
  final String official;

  Map<String, dynamic> toJson() => {'common': common, 'official': official};

  CountryNames copyWith({String? common, String? official}) => CountryNames(
    common: common ?? this.common,
    official: official ?? this.official,
  );
}
