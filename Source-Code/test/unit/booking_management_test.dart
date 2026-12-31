import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/features/home/controllers/home_controller.dart';
import 'package:groom_go/models/grooming_models.dart';

void main() {
  test('HomeController supports booking cancel with reason, reschedule & complete',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(homeControllerProvider.notifier);

    // Reschedule bk-1
    controller.rescheduleBooking(
      'bk-1',
      dateLabel: 'Mon, Jan 5',
      timeSlot: '04:30 PM',
    );
    final rescheduled = container.read(homeControllerProvider).bookingById('bk-1')!;
    expect(rescheduled.dateLabel, 'Mon, Jan 5');
    expect(rescheduled.timeSlot, '04:30 PM');

    // Cancel bk-1 with reason
    controller.cancelBooking('bk-1', reason: 'Pet unwell');
    final cancelled = container.read(homeControllerProvider).bookingById('bk-1')!;
    expect(cancelled.status, BookingStatus.cancelled);
    expect(cancelled.cancellationReason, 'Pet unwell');

    // Complete bk-2
    controller.completeBooking('bk-2');
    final completed = container.read(homeControllerProvider).bookingById('bk-2')!;
    expect(completed.status, BookingStatus.completed);
  });
}
