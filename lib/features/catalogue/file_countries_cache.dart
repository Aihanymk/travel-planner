import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/json_field_exception.dart';
import 'countries_cache.dart';
import 'country.dart';

/// The last good list, in the app's documents directory (survives restarts;
/// the temporary directory may be cleared by the system).
class FileCountriesCache implements CountriesCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/countries.json');
  }

  @override
  Future<void> save(List<Country> countries) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode([for (final c in countries) c.toJson()]),
    );
  }

  @override
  Future<List<Country>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final data = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final e in data) Country.fromJson(e as Map<String, dynamic>),
      ];
    } on FormatException {
      return null;
    } on JsonFieldException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
