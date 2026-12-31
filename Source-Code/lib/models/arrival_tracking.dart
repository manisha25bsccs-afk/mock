import 'package:equatable/equatable.dart';

/// Sequential live arrival stages for the simulated GroomGo tracker.
enum ArrivalStage {
  confirmed(
    label: 'Confirmed',
    subtitle: 'Appointment reserved & scheduled',
    etaMinutes: 25,
    distanceKm: 6.4,
    progress: 0.0,
  ),
  assigned(
    label: 'Groomer Assigned',
    subtitle: 'Kit sanitized & route prepared',
    etaMinutes: 20,
    distanceKm: 5.2,
    progress: 0.15,
  ),
  onTheWay(
    label: 'On the Way',
    subtitle: 'Mobile van departed studio',
    etaMinutes: 14,
    distanceKm: 3.6,
    progress: 0.48,
  ),
  arrivingSoon(
    label: 'Arriving Soon',
    subtitle: 'Turning onto your street',
    etaMinutes: 4,
    distanceKm: 0.9,
    progress: 0.84,
  ),
  arrived(
    label: 'Arrived',
    subtitle: 'Groomer is at your doorstep',
    etaMinutes: 0,
    distanceKm: 0.0,
    progress: 1.0,
  );

  const ArrivalStage({
    required this.label,
    required this.subtitle,
    required this.etaMinutes,
    required this.distanceKm,
    required this.progress,
  });

  final String label;
  final String subtitle;
  final int etaMinutes;
  final double distanceKm;

  /// Normalized position along the simulated route (0.0 -> 1.0).
  final double progress;

  ArrivalStage get next {
    final idx = ArrivalStage.values.indexOf(this);
    if (idx >= ArrivalStage.values.length - 1) return this;
    return ArrivalStage.values[idx + 1];
  }

  bool get isLast => this == ArrivalStage.arrived;
}

/// Immutable simulation snapshot powering [ArrivalTrackingScreen].
class ArrivalTrackingState extends Equatable {
  const ArrivalTrackingState({
    required this.bookingId,
    this.stage = ArrivalStage.onTheWay,
    this.routeProgress = 0.48,
    this.isPlaying = false,
    this.etaMinutes = 14,
    this.distanceKm = 3.6,
    this.lastUpdatedLabel = 'Just now (simulated)',
    this.isSimulated = true,
  });

  final String bookingId;
  final ArrivalStage stage;
  final double routeProgress;
  final bool isPlaying;
  final int etaMinutes;
  final double distanceKm;
  final String lastUpdatedLabel;
  final bool isSimulated;

  String get etaDisplay =>
      stage == ArrivalStage.arrived ? 'Arrived' : '$etaMinutes min';

  String get distanceDisplay => stage == ArrivalStage.arrived
      ? '0.0 km away'
      : '${distanceKm.toStringAsFixed(1)} km away';

  ArrivalTrackingState copyWith({
    ArrivalStage? stage,
    double? routeProgress,
    bool? isPlaying,
    int? etaMinutes,
    double? distanceKm,
    String? lastUpdatedLabel,
  }) {
    return ArrivalTrackingState(
      bookingId: bookingId,
      stage: stage ?? this.stage,
      routeProgress: routeProgress ?? this.routeProgress,
      isPlaying: isPlaying ?? this.isPlaying,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      distanceKm: distanceKm ?? this.distanceKm,
      lastUpdatedLabel: lastUpdatedLabel ?? this.lastUpdatedLabel,
      isSimulated: isSimulated,
    );
  }

  @override
  List<Object?> get props => [
        bookingId,
        stage,
        routeProgress,
        isPlaying,
        etaMinutes,
        distanceKm,
        lastUpdatedLabel,
        isSimulated,
      ];
}
