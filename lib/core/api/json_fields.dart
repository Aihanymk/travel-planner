import 'json_field_exception.dart';

/// Typed reads for decoded JSON. A wrong type throws [JsonFieldException]
/// with the field name, so the repository can say which field broke.
extension JsonFields on Map<String, dynamic> {
  T field<T>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw JsonFieldException(key, '$T', value);
  }

  T? optional<T>(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is T) return value;
    throw JsonFieldException(key, '$T?', value);
  }

  /// JSON has no int/double distinction: 5 decodes as int, 5.5 as double.
  double number(String key) => field<num>(key).toDouble();

  double? optionalNumber(String key) => optional<num>(key)?.toDouble();

  int integer(String key) => field<num>(key).toInt();

  int? optionalInteger(String key) => optional<num>(key)?.toInt();

  DateTime date(String key) {
    final text = field<String>(key);
    final parsed = DateTime.tryParse(text);
    if (parsed == null) throw JsonFieldException(key, 'ISO-8601 date', text);
    return parsed;
  }

  Map<String, dynamic> object(String key) => field<Map<String, dynamic>>(key);

  Map<String, dynamic>? optionalObject(String key) =>
      optional<Map<String, dynamic>>(key);

  List<dynamic> list(String key) => optional<List<dynamic>>(key) ?? const [];
}
