import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/data/breed_recommendations_data.dart';
import 'package:groom_go/data/mock_home_data.dart';
import 'package:groom_go/features/recurring/controllers/recurring_schedules_controller.dart';
import 'package:groom_go/models/recurring_schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('BreedRecommendationsData maps breeds accurately with species fallback',
      () {
    final milo = MockHomeData.pets.firstWhere((p) => p.id == 'pet-1');
    final luna = MockHomeData.pets.firstWhere((p) => p.id == 'pet-2');

    final miloRec = BreedRecommendationsData.forPet(milo);
    expect(miloRec.recommendedPackageId, 'full_grooming');
    expect(miloRec.recommendedFrequency, GroomingFrequency.every6Weeks);

    final lunaRec = BreedRecommendationsData.forPet(luna);
    expect(lunaRec.recommendedPackageId, 'premium_spa');
    expect(lunaRec.recommendedFrequency, GroomingFrequency.every4Weeks);

    final customDogRec =
        BreedRecommendationsData.forPet(milo.copyWith(breed: 'Rare Mix'));
    expect(customDogRec.recommendedPackageId, 'full_grooming');
  });

  test('RecurringSchedulesController CRUD, toggle reminder & advance next cycle',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(recurringSchedulesProvider.notifier);
    final initial = container.read(recurringSchedulesProvider);
    expect(initial.length, 2);

    final baseDate = DateTime(2027, 1, 10);
    final created = controller.addSchedule(
      petId: 'pet-3',
      petName: 'Rocky',
      packageId: 'basic_bath',
      packageName: 'Basic Bath',
      frequency: GroomingFrequency.every4Weeks,
      preferredDay: 'Sunday',
      preferredTimeSlot: '09:30 AM',
      nextAppointmentDate: baseDate,
      reminderEnabled: true,
      reminderDaysBefore: 2,
    );

    expect(created.reminderSummary, contains('2 days before'));

    // JSON round-trip
    final restored = RecurringSchedule.fromJson(created.toJson());
    expect(restored, created);

    // Toggle reminder off
    controller.toggleReminder(created.id);
    expect(
      container
          .read(recurringSchedulesProvider)
          .firstWhere((s) => s.id == created.id)
          .reminderEnabled,
      isFalse,
    );

    // Advance next cycle by 28 days
    controller.markDoneAndAdvance(created.id);
    final advanced = container
        .read(recurringSchedulesProvider)
        .firstWhere((s) => s.id == created.id);
    expect(
      advanced.nextAppointmentDate,
      baseDate.add(const Duration(days: 28)),
    );

    // Remove schedule
    controller.removeSchedule(created.id);
    expect(
      container
          .read(recurringSchedulesProvider)
          .any((s) => s.id == created.id),
      isFalse,
    );
  });
}
