import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/core/theme/theme_provider.dart';
import 'package:groom_go/data/local_database_service.dart';
import 'package:groom_go/features/home/controllers/home_controller.dart';
import 'package:groom_go/features/profile/controllers/addresses_controller.dart';
import 'package:groom_go/features/recurring/controllers/recurring_schedules_controller.dart';
import 'package:groom_go/models/grooming_models.dart';
import 'package:groom_go/models/pet.dart';
import 'package:groom_go/models/recurring_schedule.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Pets, bookings, schedules, addresses & theme survive app restart',
      () async {
    final db = LocalDatabaseService();
    await db.ensureSchema();

    // Session 1: mutate state across controllers
    final session1 = ProviderContainer();
    final createdPet = session1.read(homeControllerProvider.notifier).addPet(
          name: 'Buddy',
          species: PetSpecies.dog,
          breed: 'Labrador Retriever',
          ageLabel: '3 yrs',
          weightKg: 28.0,
          gender: PetGender.male,
        );
    final createdBooking =
        session1.read(homeControllerProvider.notifier).addBooking(
              pet: createdPet,
              service: const GroomingCategory(
                id: 'full_grooming',
                label: 'Full Grooming',
                subtitle: 'Full service',
                startingPrice: 1199,
                icon: Icons.content_cut_rounded,
              ),
              studioName: 'GroomGo Home Van',
              dateLabel: 'Tue, Jan 6',
              timeSlot: '02:30 PM',
              finalPrice: 1399,
              serviceMode: 'Home Service',
              serviceAddress: 'Flat 101, Green Park',
              pincode: '560038',
            );
    final createdSchedule =
        session1.read(recurringSchedulesProvider.notifier).addSchedule(
              petId: createdPet.id,
              petName: createdPet.name,
              packageId: 'full_grooming',
              packageName: 'Full Grooming',
              frequency: GroomingFrequency.every4Weeks,
              preferredDay: 'Tuesday',
              preferredTimeSlot: '02:30 PM',
              nextAppointmentDate: DateTime(2027, 2, 2),
            );
    session1.read(addressesProvider.notifier).addAddress(
          label: 'Villa',
          street: '12 Palm Avenue',
          city: 'Bengaluru',
          pincode: '560001',
          makeDefault: true,
        );
    session1.read(themeModeProvider.notifier).setMode(ThemeMode.dark);
    session1.dispose();

    // Allow fire-and-forget writes to settle
    await Future<void>.delayed(const Duration(milliseconds: 50));

    // Session 2: brand-new ProviderContainer simulating app restart
    final session2 = ProviderContainer();
    addTearDown(session2.dispose);
    await session2.read(homeControllerProvider.notifier).hydrate();
    await session2.read(recurringSchedulesProvider.notifier).hydrate();
    await session2.read(addressesProvider.notifier).hydrate();
    await session2.read(themeModeProvider.notifier).hydrate();

    expect(
      session2.read(homeControllerProvider).petById(createdPet.id)?.name,
      'Buddy',
    );
    expect(
      session2
          .read(homeControllerProvider)
          .bookingById(createdBooking.id)
          ?.serviceAddress,
      'Flat 101, Green Park',
    );
    expect(
      session2
          .read(recurringSchedulesProvider)
          .any((s) => s.id == createdSchedule.id),
      isTrue,
    );
    expect(
      session2.read(addressesProvider.notifier).defaultAddress?.label,
      'Villa',
    );
    expect(session2.read(themeModeProvider), ThemeMode.dark);
  });
}
