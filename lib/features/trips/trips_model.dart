import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trips_repository.dart';

/// The list shows what the server answered, never a local guess:
/// a created trip comes back with the server's id before it is added,
/// a deleted one disappears only after the server said yes.
class TripsModel extends ChangeNotifier {
  TripsModel(this._repo);

  final TripsRepository _repo;

  List<Trip> _items = const [];
  ApiException? _error;
  bool _loading = false;
  final Set<String> _deleting = {};
  bool _disposed = false;

  List<Trip> get items => _items;
  ApiException? get error => _error;
  bool get loading => _loading;
  int get count => _items.length;
  bool isDeleting(String id) => _deleting.contains(id);

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      _items = await _repo.getAll();
    } on ApiException catch (e) {
      _error = e;
    } finally {
      _loading = false;
      _notify();
    }
  }

  /// Creates or updates; throws ApiException so the form can show it.
  Future<Trip> save(Trip trip) async {
    final isNew = trip.id == null;
    final saved = isNew ? await _repo.create(trip) : await _repo.update(trip);
    _items = isNew
        ? [..._items, saved]
        : [for (final t in _items) t.id == saved.id ? saved : t];
    _notify();
    return saved;
  }

  Future<void> delete(Trip trip) async {
    final id = trip.id;
    if (id == null || _deleting.contains(id)) return;
    _deleting.add(id);
    _notify();
    try {
      await _repo.delete(id);
      _items = [
        for (final t in _items)
          if (t.id != id) t,
      ];
    } finally {
      _deleting.remove(id);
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
