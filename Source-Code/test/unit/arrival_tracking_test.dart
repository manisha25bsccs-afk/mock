import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/features/tracking/controllers/arrival_tracking_controller.dart';
import 'package:groom_go/models/arrival_tracking.dart';

void main() {
  test('ArrivalTrackingController simulates stages, progress, ETA & reset', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final provider = arrivalTrackingProvider('bk-1');
    final initial = container.read(provider);
    expect(initial.isSimulated, isTrue);
    expect(initial.stage, ArrivalStage.onTheWay);
    expect(initial.etaMinutes, 14);

    final controller = container.read(provider.notifier);

    // Advance stage -> Arriving Soon
    controller.advanceStage();
    final soon = container.read(provider);
    expect(soon.stage, ArrivalStage.arrivingSoon);
    expect(soon.etaMinutes, 4);

    // Advance stage -> Arrived
    controller.advanceStage();
    final arrived = container.read(provider);
    expect(arrived.stage, ArrivalStage.arrived);
    expect(arrived.etaDisplay, 'Arrived');
    expect(arrived.routeProgress, 1.0);

    // Reset returns to Confirmed (0.0)
    controller.reset();
    final reset = container.read(provider);
    expect(reset.stage, ArrivalStage.confirmed);
    expect(reset.routeProgress, 0.0);

    // Tick advances progress smoothly
    controller.tick();
    expect(container.read(provider).routeProgress, greaterThan(0.0));
  });
}
