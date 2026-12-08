import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'countries_repository.dart';
import 'country.dart';

/// Lives as long as the detail route. If the user pops while [load] is in
/// flight, the model is disposed and the late answer is ignored.
class CountryDetailModel extends ChangeNotifier {
  CountryDetailModel(this._repo, this._country);

  final CountriesRepository _repo;
  Country _country;
  bool _loading = false;
  ApiException? _error;
  bool _disposed = false;

  Country get country => _country;
  bool get loading => _loading;
  ApiException? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      final fresh = await _repo.getByCode(_country.code);
      if (_disposed) return;
      _country = fresh;
    } on ApiException catch (e) {
      if (_disposed) return;
      _error = e;
    } finally {
      _loading = false;
      _notify();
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
