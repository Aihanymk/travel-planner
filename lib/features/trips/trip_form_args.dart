import 'trip.dart';

/// What the form opens with: an existing trip to edit, or a new one,
/// optionally for a country picked in the catalogue.
class TripFormArgs {
  const TripFormArgs.edit(Trip this.trip)
    : countryCode = null,
      countryName = null;

  const TripFormArgs.newFor(String this.countryCode, String this.countryName)
    : trip = null;

  const TripFormArgs.empty()
    : trip = null,
      countryCode = null,
      countryName = null;

  final Trip? trip;
  final String? countryCode;
  final String? countryName;
}
