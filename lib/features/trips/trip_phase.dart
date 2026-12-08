enum TripPhase {
  upcoming('Upcoming'),
  ongoing('Now'),
  past('Past');

  const TripPhase(this.label);

  final String label;
}
