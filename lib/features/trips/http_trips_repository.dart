import 'dart:developer';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field_exception.dart';
import 'trip.dart';
import 'trips_repository.dart';

/// Full CRUD against the MockAPI resource `trips`.
class HttpTripsRepository implements TripsRepository {
  HttpTripsRepository(this._api, {String basePath = '/api/v1'})
    : _path = '$basePath/trips';

  final ApiClient _api;
  final String _path;

  @override
  Future<List<Trip>> getAll() async {
    final response = await _api.get(_path);
    final body = _api.decode(response);
    return _parse(
      () => [
        for (final e in body as List<dynamic>)
          Trip.fromJson(e as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<Trip> getById(String id) async {
    final response = await _api.get('$_path/$id');
    final body = _api.decode(response);
    return _parse(() => Trip.fromJson(body as Map<String, dynamic>));
  }

  @override
  Future<Trip> create(Trip trip) async {
    final response = await _api.post(_path, trip.toJson()..remove('id'));
    _expect(response.statusCode, {201}, 'create');
    final body = _api.decode(response);
    return _parse(() => Trip.fromJson(body as Map<String, dynamic>));
  }

  @override
  Future<Trip> update(Trip trip) async {
    final id = trip.id;
    if (id == null) throw ArgumentError('update needs a trip with an id');
    final response = await _api.put('$_path/$id', trip.toJson()..remove('id'));
    _expect(response.statusCode, {200}, 'update');
    final body = _api.decode(response);
    return _parse(() => Trip.fromJson(body as Map<String, dynamic>));
  }

  @override
  Future<void> delete(String id) async {
    final response = await _api.delete('$_path/$id');
    _expect(response.statusCode, {200, 204}, 'delete');
  }

  void _expect(int status, Set<int> allowed, String action) {
    if (!allowed.contains(status)) {
      throw BadResponseException('trips: $action returned $status');
    }
  }

  T _parse<T>(T Function() build) {
    try {
      return build();
    } on JsonFieldException catch (e, st) {
      log('trips: $e', name: 'api', error: e, stackTrace: st);
      throw BadResponseException('trips.$e');
    } on TypeError catch (e, st) {
      log('trips: $e', name: 'api', error: e, stackTrace: st);
      throw BadResponseException('trips: $e');
    }
  }
}
