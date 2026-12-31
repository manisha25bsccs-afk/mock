import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/features/home/controllers/home_controller.dart';
import 'package:groom_go/models/pet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Pet serializes preferences, allergies, instructions and history', () {
    const pet = Pet(
      id: 'p-detail',
      name: 'Milo',
      species: PetSpecies.dog,
      breed: 'Golden Retriever',
      ageLabel: '2 yrs',
      weightKg: 26.5,
      nextDueLabel: 'Bath due in 3 days',
      accentColorHex: 0xFFC28E36,
      groomingPreferences: ['Lukewarm bath', 'De-shedding brush'],
      allergies: ['Sulfates'],
      specialInstructions: 'Keep dryer on low speed.',
      groomingHistory: [
        GroomingHistoryEntry(
          id: 'gh-10',
          dateLabel: 'Dec 10, 2026',
          serviceName: 'Full Groom',
          studioName: 'PawSpa Atelier',
          stylistName: 'Rhea Nair',
          price: 1299,
          rating: 5.0,
          notes: 'Smooth finish.',
        ),
      ],
    );

    final restored = Pet.fromJson(pet.toJson());
    expect(restored, pet);
    expect(restored.groomingPreferences, ['Lukewarm bath', 'De-shedding brush']);
    expect(restored.allergies, ['Sulfates']);
    expect(restored.effectiveInstructions, 'Keep dryer on low speed.');
    expect(restored.groomingHistory.length, 1);
  });

  test('HomeController manages preferences, allergies, instructions and history',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(homeControllerProvider.notifier);
    const petId = 'pet-1';

    controller.addGroomingPreference(petId, 'Teddy bear cut');
    controller.addGroomingPreference(petId, 'teddy bear cut'); // duplicate ignored
    expect(
      container.read(homeControllerProvider).petById(petId)!.groomingPreferences,
      contains('Teddy bear cut'),
    );

    controller.removeGroomingPreference(petId, 'Teddy bear cut');
    expect(
      container.read(homeControllerProvider).petById(petId)!.groomingPreferences,
      isNot(contains('Teddy bear cut')),
    );

    controller.addAllergy(petId, 'Chicken treats');
    expect(
      container.read(homeControllerProvider).petById(petId)!.allergies,
      contains('Chicken treats'),
    );
    controller.removeAllergy(petId, 'Chicken treats');
    expect(
      container.read(homeControllerProvider).petById(petId)!.allergies,
      isNot(contains('Chicken treats')),
    );

    controller.updateSpecialInstructions(petId, 'Use quiet clippers only.');
    expect(
      container
          .read(homeControllerProvider)
          .petById(petId)!
          .effectiveInstructions,
      'Use quiet clippers only.',
    );

    final beforeCount = container
        .read(homeControllerProvider)
        .petById(petId)!
        .groomingHistory
        .length;
    controller.addGroomingHistoryEntry(
      petId,
      const GroomingHistoryEntry(
        id: 'gh-new',
        dateLabel: 'Dec 31, 2026',
        serviceName: 'Nail Trim',
        studioName: 'PawSpa Atelier',
        stylistName: 'Karan Verma',
        price: 299,
      ),
    );
    expect(
      container
          .read(homeControllerProvider)
          .petById(petId)!
          .groomingHistory
          .length,
      beforeCount + 1,
    );
  });
}
