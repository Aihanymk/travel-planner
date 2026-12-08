import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'countries_repository.dart';
import 'country.dart';

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repo, {String? region}) : _region = region;

  final CountriesRepository _repo;

  List<Country> _items = const [];
  ApiException? _error;
  bool _loading = false;
  bool _fromCache = false;
  String _query = '';
  String? _region;

  int _generation = 0;
  bool _disposed = false;

  List<Country> get items => _items;
  ApiException? get error => _error;
  bool get loading => _loading;
  bool get fromCache => _fromCache;
  String get query => _query;
  String? get region => _region;

  Future<void> search(String query) {
    _query = query.trim();
    return load();
  }

  Future<void> setRegion(String? region) {
    _region = region;
    return load();
  }

  Future<void> load() async {
    // Every call gets a number; an answer that arrives after a newer request
    // started is ignored, so a slow "ja" can never overwrite a fast "jap".
    final generation = ++_generation;
    _loading = true;
    _error = null;
    _notify();
    try {
      final result = await _repo.search(query: _query, region: _region);
      if (generation != _generation) return;
      _items = result.items;
      _fromCache = result.fromCache;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _error = e;
      _fromCache = false;
    } finally {
      if (generation == _generation) {
        _loading = false;
        _notify();
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
