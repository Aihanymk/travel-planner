import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field_exception.dart';
import '../../core/api/json_fields.dart';
import 'countries_cache.dart';
import 'countries_repository.dart';
import 'country.dart';

/// REST Countries v5: records are in `data.objects`.
class HttpCountriesRepository implements CountriesRepository {
  HttpCountriesRepository(this._api, this._cache);

  static const _root = '/countries/v5';

  final ApiClient _api;
  final CountriesCache _cache;

  @override
  Future<CountriesResult> search({String query = '', String? region}) async {
    try {
      final response = await _api.get(
        _root,
        query: {
          'limit': '100',
          if (query.isNotEmpty) 'q': query,
          if (region != null) 'region': region,
        },
      );
      final items = _parseList(_api.decode(response));
      if (query.isEmpty && region == null) await _cache.save(items);
      return (items: items, fromCache: false);
    } on NotFoundException {
      return (items: <Country>[], fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: _filter(saved, query, region), fromCache: true);
    }
  }

  @override
  Future<Country> getByCode(String code) async {
    final response = await _api.get('$_root/codes.alpha_3/$code');
    final items = _parseList(_api.decode(response));
    if (items.isEmpty) throw const NotFoundException();
    return items.first;
  }

  List<Country> _parseList(Object? body) => _parse(() {
    final data = (body as Map<String, dynamic>).object('data');
    return [
      for (final e in data.list('objects'))
        Country.fromJson(e as Map<String, dynamic>),
    ];
  });

  T _parse<T>(T Function() build) {
    try {
      return build();
    } on JsonFieldException catch (e, st) {
      log('countries: $e', name: 'api', error: e, stackTrace: st);
      throw BadResponseException('countries.$e');
    } on TypeError catch (e, st) {
      log('countries: $e', name: 'api', error: e, stackTrace: st);
      throw BadResponseException('countries: $e');
    }
  }

  /// Offline only: the saved list filtered on the phone. Online search always
  /// goes through the API's own query.
  List<Country> _filter(List<Country> all, String query, String? region) {
    final q = query.toLowerCase();
    return [
      for (final c in all)
        if ((region == null || c.region == region) &&
            (q.isEmpty || c.name.toLowerCase().contains(q)))
          c,
    ];
  }
}
