import 'trip.dart';

abstract interface class TripsRepository {
  Future<List<Trip>> getAll();

  Future<Trip> getById(String id);

  /// Returns the trip as the server saved it, with its new id.
  Future<Trip> create(Trip trip);

  Future<Trip> update(Trip trip);

  Future<void> delete(String id);
}
