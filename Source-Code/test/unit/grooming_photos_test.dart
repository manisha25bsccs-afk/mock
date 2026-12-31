import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/features/photos/controllers/grooming_photos_controller.dart';
import 'package:groom_go/models/grooming_photo_set.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('GroomingPhotoSet serializes and decodes base64 photos', () {
    const set = GroomingPhotoSet(
      id: 'ps-test',
      petId: 'pet-1',
      petName: 'Milo',
      bookingId: 'bk-1',
      bookingCode: 'GG-4821',
      serviceName: 'Full Grooming',
      dateLabel: 'Dec 31, 2026',
      caption: 'Fresh trim',
      beforeBase64: 'AAAA',
      afterBase64: 'BBBB',
    );

    final restored = GroomingPhotoSet.fromJson(set.toJson());
    expect(restored, set);
    expect(restored.hasBothPhotos, isTrue);
    expect(restored.beforeBytes, isNotNull);
    expect(restored.afterBytes, isNotNull);
  });

  test('GroomingPhotosController associates photos with pets & bookings', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final controller = container.read(groomingPhotosProvider.notifier);
    expect(controller.forPet('pet-1'), isNotEmpty);
    expect(controller.forBooking('bk-1'), isNotEmpty);

    final added = controller.addPhotoSet(
      petId: 'pet-3',
      petName: 'Rocky',
      bookingId: 'bk-3',
      bookingCode: 'GG-4712',
      serviceName: 'Basic Bath',
      dateLabel: 'Dec 31, 2026',
      caption: 'Super clean coat!',
    );

    expect(controller.forPet('pet-3').first.id, added.id);
    expect(controller.forBooking('bk-3').first.id, added.id);

    controller.updatePhotoSet(added.copyWith(caption: 'Updated caption'));
    expect(controller.byId(added.id)?.caption, 'Updated caption');

    controller.removePhotoSet(added.id);
    expect(controller.byId(added.id), isNull);
  });
}
