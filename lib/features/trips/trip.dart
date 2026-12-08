import '../../core/api/json_fields.dart';
import 'trip_phase.dart';
import 'trip_status.dart';

/// One trip in my collection (MockAPI resource `trips`).
class Trip {
  const Trip({
    this.id,
    required this.countryCode,
    required this.countryName,
    required this.startDate,
    required this.endDate,
    required this.budget,
    this.notes,
    required this.rating,
    required this.status,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json.field<String>('id'),
    countryCode: json.field<String>('countryCode'),
    countryName: json.field<String>('countryName'),
    startDate: json.date('startDate'),
    endDate: json.date('endDate'),
    budget: json.number('budget'),
    notes: json.optional<String>('notes'),
    rating: json.integer('rating'),
    status: TripStatus.fromName(json.field<String>('status')),
  );

  /// Null until the server assigns one.
  final String? id;
  final String countryCode;
  final String countryName;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String? notes;
  final int rating;
  final TripStatus status;

  /// Derived in the model, never in build().
  int get nights => endDate.difference(startDate).inDays;

  TripPhase phaseOn(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    if (day.isBefore(_dateOnly(startDate))) return TripPhase.upcoming;
    if (day.isAfter(_dateOnly(endDate))) return TripPhase.past;
    return TripPhase.ongoing;
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'countryCode': countryCode,
    'countryName': countryName,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'notes': notes,
    'rating': rating,
    'status': status.name,
  };

  Trip copyWith({
    String? id,
    String? countryCode,
    String? countryName,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
    TripStatus? status,
  }) => Trip(
    id: id ?? this.id,
    countryCode: countryCode ?? this.countryCode,
    countryName: countryName ?? this.countryName,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    notes: notes ?? this.notes,
    rating: rating ?? this.rating,
    status: status ?? this.status,
  );
}
