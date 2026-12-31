import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/features/packages/controllers/packages_controller.dart';
import 'package:groom_go/models/grooming_package.dart';
import 'package:groom_go/models/pet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Contains all 5 required GroomGo packages', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final names = container
        .read(packagesControllerProvider)
        .packages
        .map((p) => p.name)
        .toList();
    expect(
      names,
      [
        'Basic Bath',
        'Full Grooming',
        'Nail Care',
        'Tick Treatment',
        'Premium Spa',
      ],
    );
  });

  test('Dynamic pricing, configurable price updates, reset and JSON round-trip',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(packagesControllerProvider.notifier);
    final bath = container
        .read(packagesControllerProvider)
        .packageById('basic_bath')!;

    expect(bath.priceForSize(PetSize.small), 499);
    expect(bath.priceForSize(PetSize.medium), 699);
    expect(bath.priceForSize(PetSize.large), 899);

    controller.updatePackageDetails(
      packageId: 'basic_bath',
      basePrice: 549,
      durationMinutes: 45,
      description: 'Updated gentle bath.',
    );
    final updated = container
        .read(packagesControllerProvider)
        .packageById('basic_bath')!;
    expect(updated.basePrice, 549);
    expect(updated.durationMinutes, 45);
    expect(updated.priceForSize(PetSize.medium), 749);

    // JSON round-trip
    final restored = GroomingPackage.fromJson(updated.toJson());
    expect(restored, updated);

    // Cats filter hides dog-only Tick Treatment
    controller.setSpeciesFilter(PetSpecies.cat);
    final catNames = container
        .read(packagesControllerProvider)
        .filteredPackages
        .map((p) => p.name)
        .toList();
    expect(catNames, isNot(contains('Tick Treatment')));

    // Reset restores defaults
    controller.resetDefaults();
    expect(
      container
          .read(packagesControllerProvider)
          .packageById('basic_bath')!
          .basePrice,
      499,
    );
  });
}
