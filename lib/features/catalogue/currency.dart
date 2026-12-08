import '../../core/api/json_fields.dart';

class Currency {
  const Currency({required this.code, required this.name, this.symbol});

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
    code: json.field<String>('code'),
    name: json.field<String>('name'),
    symbol: json.optional<String>('symbol'),
  );

  final String code;
  final String name;
  final String? symbol;

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'symbol': symbol,
  };

  Currency copyWith({String? code, String? name, String? symbol}) => Currency(
    code: code ?? this.code,
    name: name ?? this.name,
    symbol: symbol ?? this.symbol,
  );
}
