import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/arrival_tracking.dart';

/// Drives the clearly labelled simulated GPS arrival experience.
///
/// Replace the internal timer/interpolation logic with a real GPS stream
/// (e.g., WebSocket / Firestore / Geolocator) once backend telemetry exists.
class ArrivalTrackingController extends Notifier<ArrivalTrackingState> {
  ArrivalTrackingController(this.bookingId);

  final String bookingId;
  Timer? _timer;

  @override
  ArrivalTrackingState build() {
    ref.onDispose(_cancelTimer);
    return ArrivalTrackingState(bookingId: bookingId);
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void togglePlay() {
    if (state.isPlaying) {
      pause();
    } else {
      play();
    }
  }

  void play() {
    if (state.stage.isLast) {
      reset();
    }
    _cancelTimer();
    state = state.copyWith(
      isPlaying: true,
      lastUpdatedLabel: 'Live simulation running',
    );
    _timer = Timer.periodic(
      const Duration(milliseconds: 900),
      (_) => tick(),
    );
  }

  void pause() {
    _cancelTimer();
    state = state.copyWith(
      isPlaying: false,
      lastUpdatedLabel: 'Simulation paused',
    );
  }

  /// Advances the simulated route marker smoothly toward the destination.
  void tick() {
    final nextProgress = (state.routeProgress + 0.08).clamp(0.0, 1.0);
    final stage = _stageForProgress(nextProgress);
    final remaining = (1.0 - nextProgress).clamp(0.0, 1.0);
    final eta = stage.isLast ? 0 : (remaining * 25).ceil().clamp(1, 25);
    final distance = stage.isLast
        ? 0.0
        : double.parse((remaining * 6.4).toStringAsFixed(1));

    state = state.copyWith(
      routeProgress: nextProgress,
      stage: stage,
      etaMinutes: eta,
      distanceKm: distance,
      lastUpdatedLabel:
          stage.isLast ? 'Arrived (simulated)' : 'Updated just now (simulated)',
      isPlaying: stage.isLast ? false : state.isPlaying,
    );

    if (stage.isLast) {
      _cancelTimer();
    }
  }

  /// Jumps directly to the next arrival milestone stage.
  void advanceStage() {
    _cancelTimer();
    final next = state.stage.next;
    state = state.copyWith(
      stage: next,
      routeProgress: next.progress,
      etaMinutes: next.etaMinutes,
      distanceKm: next.distanceKm,
      isPlaying: false,
      lastUpdatedLabel:
          next.isLast ? 'Arrived (simulated)' : 'Stage updated (simulated)',
    );
  }

  void setStage(ArrivalStage stage) {
    _cancelTimer();
    state = state.copyWith(
      stage: stage,
      routeProgress: stage.progress,
      etaMinutes: stage.etaMinutes,
      distanceKm: stage.distanceKm,
      isPlaying: false,
      lastUpdatedLabel: 'Simulated jump to ${stage.label}',
    );
  }

  void reset() {
    _cancelTimer();
    state = ArrivalTrackingState(
      bookingId: bookingId,
      stage: ArrivalStage.confirmed,
      routeProgress: 0.0,
      etaMinutes: ArrivalStage.confirmed.etaMinutes,
      distanceKm: ArrivalStage.confirmed.distanceKm,
      isPlaying: false,
      lastUpdatedLabel: 'Simulation reset',
    );
  }

  ArrivalStage _stageForProgress(double progress) {
    if (progress >= 0.99) return ArrivalStage.arrived;
    if (progress >= 0.78) return ArrivalStage.arrivingSoon;
    if (progress >= 0.30) return ArrivalStage.onTheWay;
    if (progress >= 0.10) return ArrivalStage.assigned;
    return ArrivalStage.confirmed;
  }
}

final arrivalTrackingProvider = NotifierProvider.autoDispose
    .family<ArrivalTrackingController, ArrivalTrackingState, String>(
  ArrivalTrackingController.new,
);
