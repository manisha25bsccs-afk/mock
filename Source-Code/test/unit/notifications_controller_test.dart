import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/features/notifications/controllers/notifications_controller.dart';
import 'package:groom_go/models/app_notification.dart';
import 'package:groom_go/models/grooming_models.dart';
import 'package:groom_go/models/pet.dart';
import 'package:groom_go/models/recurring_schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('NotificationsController creates booking, appointment & recurring alerts',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(notificationsProvider.notifier);
    final initialCount = container.read(notificationsProvider).items.length;

    const booking = PetBooking(
      id: 'bk-99',
      bookingCode: 'GG-9099',
      petName: 'Milo',
      petSpecies: PetSpecies.dog,
      serviceName: 'Full Grooming',
      categoryId: 'full_grooming',
      studioName: 'GroomGo Home Van',
      dateLabel: 'Mon, Jan 5',
      timeSlot: '10:30 AM',
      durationMinutes: 75,
      price: 1199,
      status: BookingStatus.upcoming,
    );

    final conf = controller.notifyBookingConfirmed(booking);
    expect(conf, isNotNull);
    expect(conf!.category, NotificationCategory.bookingConfirmation);

    final reminder = controller.scheduleAppointmentReminder(booking);
    expect(reminder, isNotNull);
    expect(reminder!.category, NotificationCategory.appointment);

    final schedule = RecurringSchedule(
      id: 'rec-99',
      petId: 'pet-1',
      petName: 'Milo',
      packageId: 'basic_bath',
      packageName: 'Basic Bath',
      frequency: GroomingFrequency.every4Weeks,
      preferredDay: 'Saturday',
      preferredTimeSlot: '10:30 AM',
      nextAppointmentDate: DateTime(2027, 1, 20),
    );
    final recNotif = controller.syncRecurringReminder(schedule);
    expect(recNotif, isNotNull);
    expect(recNotif!.category, NotificationCategory.recurringSchedule);

    expect(
      container.read(notificationsProvider).items.length,
      initialCount + 3,
    );

    // JSON round-trip check
    final restored = AppNotification.fromJson(conf.toJson());
    expect(restored, conf);

    // Preference opt-out suppresses new confirmations
    controller.updatePreferences(
      const NotificationPreferences(confirmationsEnabled: false),
    );
    expect(controller.notifyBookingConfirmed(booking), isNull);

    // Mark all read & dismiss
    controller.markAllAsRead();
    expect(container.read(notificationsProvider).unreadCount, 0);

    controller.dismiss(conf.id);
    expect(
      container.read(notificationsProvider).items.any((n) => n.id == conf.id),
      isFalse,
    );
  });
}
