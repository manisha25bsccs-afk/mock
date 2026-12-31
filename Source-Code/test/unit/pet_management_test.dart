import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/data/pet_breeds.dart';
import 'package:groom_go/features/home/controllers/home_controller.dart';
import 'package:groom_go/models/pet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Pet serializes and deserializes with gender and base64 photo', () {
    const pet = Pet(
      id: 'p1',
      name: 'Coco',
      species: PetSpecies.dog,
      breed: 'Shih Tzu',
      ageLabel: '2 yrs',
      weightKg: 6.4,
      gender: PetGender.female,
      nextDueLabel: 'Due soon',
      accentColorHex: 0xFFC28E36,
      photoBase64: 'AAAA',
      notes: 'Gentle brush only',
    );

    final restored = Pet.fromJson(pet.toJson());
    expect(restored, pet);
    expect(restored.photoBytes, isNotNull);
    expect(restored.genderLabel, 'Female');
  });

  test('HomeController supports create, update, and delete pet operations', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(homeControllerProvider.notifier);
    final initialCount = container.read(homeControllerProvider).pets.length;

    final created = controller.addPet(
      name: 'Bella',
      species: PetSpecies.cat,
      breed: 'Ragdoll',
      ageLabel: '1 yr',
      weightKg: 3.8,
      gender: PetGender.female,
      notes: 'Calm cat',
    );
    expect(
      container.read(homeControllerProvider).pets.length,
      initialCount + 1,
    );

    final updated = created.copyWith(name: 'Bella Rose', weightKg: 4.1);
    controller.updatePet(updated);
    final fetched = container.read(homeControllerProvider).petById(created.id);
    expect(fetched?.name, 'Bella Rose');
    expect(fetched?.weightKg, 4.1);

    controller.removePet(created.id);
    expect(container.read(homeControllerProvider).petById(created.id), isNull);
  });

  test('PetCatalog returns distinct breeds for dogs and cats', () {
    expect(PetCatalog.breedsFor(PetSpecies.dog), contains('Golden Retriever'));
    expect(PetCatalog.breedsFor(PetSpecies.cat), contains('Persian Cat'));
    expect(PetCatalog.breedsFor(PetSpecies.dog), contains('Other'));
    expect(PetCatalog.breedsFor(PetSpecies.cat), contains('Other'));
  });
}
