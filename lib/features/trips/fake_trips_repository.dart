import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_status.dart';
import 'trips_repository.dart';

/// An in-memory server: deterministic ids, [fail] makes every call throw
/// NoConnectionException.
class FakeTripsRepository implements TripsRepository {
  FakeTripsRepository({this.fail = false, this.delay = Duration.zero});

  final bool fail;
  final Duration delay;

  int _nextId = 3;

  final List<Trip> _trips = [
    Trip(
      id: '1',
      countryCode: 'JPN',
      countryName: 'Japan',
      startDate: DateTime(2027, 4, 1),
      endDate: DateTime(2027, 4, 10),
      budget: 2500,
      notes: 'Cherry blossom in Kyoto',
      rating: 5,
      status: TripStatus.booked,
    ),
    Trip(
      id: '2',
      countryCode: 'KAZ',
      countryName: 'Kazakhstan',
      startDate: DateTime(2026, 7, 5),
      endDate: DateTime(2026, 7, 12),
      budget: 400,
      notes: 'Charyn Canyon and Kolsai lakes',
      rating: 4,
      status: TripStatus.done,
    ),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<Trip>> getAll() async {
    await _wait();
    return List.unmodifiable(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    await _wait();
    for (final t in _trips) {
      if (t.id == id) return t;
    }
    throw const NotFoundException();
  }

  @override
  Future<Trip> create(Trip trip) async {
    await _wait();
    final saved = trip.copyWith(id: '${_nextId++}');
    _trips.add(saved);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _wait();
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index < 0) throw const NotFoundException();
    _trips[index] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final before = _trips.length;
    _trips.removeWhere((t) => t.id == id);
    if (_trips.length == before) throw const NotFoundException();
  }
}
