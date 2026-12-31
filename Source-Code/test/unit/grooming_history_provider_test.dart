import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/features/history/providers/grooming_history_provider.dart';
import 'package:groom_go/features/home/controllers/home_controller.dart';
import 'package:groom_go/models/pet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('groomingHistoryProvider aggregates pet history, notes & before/after photos',
      () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final initial = container.read(groomingHistoryProvider);
    expect(initial.length, greaterThanOrEqualTo(4));

    // Milo's Dec 10 Full Groom matches bundled before/after photo set ps-1
    final miloFullGroom = initial.firstWhere((r) => r.id == 'gh-1');
    expect(miloFullGroom.pet.name, 'Milo');
    expect(miloFullGroom.hasPhotos, isTrue);
    expect(miloFullGroom.photoSet?.id, 'ps-1');
    expect(miloFullGroom.notes, isNotEmpty);

    // Adding a new pet history entry immediately updates the provider
    container.read(homeControllerProvider.notifier).addGroomingHistoryEntry(
          'pet-3',
          const GroomingHistoryEntry(
            id: 'gh-live',
            dateLabel: 'Dec 31, 2026',
            serviceName: 'Nail Care',
            studioName: 'PawSpa Atelier',
            stylistName: 'Karan Verma',
            price: 299,
            notes: 'Quick express trim.',
          ),
        );

    final updated = container.read(groomingHistoryProvider);
    expect(updated.any((r) => r.id == 'gh-live'), isTrue);
  });
}
