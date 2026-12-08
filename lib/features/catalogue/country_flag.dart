import '../../core/api/json_fields.dart';

class CountryFlag {
  const CountryFlag({this.emoji, this.pngUrl, this.description});

  factory CountryFlag.fromJson(Map<String, dynamic> json) => CountryFlag(
    emoji: json.optional<String>('emoji'),
    pngUrl: json.optional<String>('url_png'),
    description: json.optional<String>('description'),
  );

  final String? emoji;
  final String? pngUrl;
  final String? description;

  Map<String, dynamic> toJson() => {
    'emoji': emoji,
    'url_png': pngUrl,
    'description': description,
  };

  CountryFlag copyWith({String? emoji, String? pngUrl, String? description}) =>
      CountryFlag(
        emoji: emoji ?? this.emoji,
        pngUrl: pngUrl ?? this.pngUrl,
        description: description ?? this.description,
      );
}
