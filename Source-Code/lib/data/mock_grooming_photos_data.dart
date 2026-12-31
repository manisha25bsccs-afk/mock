import '../models/grooming_photo_set.dart';

/// Clearly labelled sample before-and-after grooming photos bundled for demo.
abstract final class MockGroomingPhotosData {
  static const String sampleDisclaimer =
      'Sample Photos — Preloaded before & after cards are demo illustrations. Upload your own photos via "+ Upload".';

  static const List<GroomingPhotoSet> defaults = [
    GroomingPhotoSet(
      id: 'ps-1',
      petId: 'pet-1',
      petName: 'Milo',
      bookingId: 'bk-1',
      bookingCode: 'GG-4821',
      serviceName: 'Signature Full Groom',
      dateLabel: 'Dec 10, 2026',
      caption: 'Double-coat blowout, feather trim & smooth paw rounding.',
      beforeAsset: 'assets/images/milo_before.jpg',
      afterAsset: 'assets/images/milo_after.jpg',
      isSampleData: true,
    ),
    GroomingPhotoSet(
      id: 'ps-2',
      petId: 'pet-2',
      petName: 'Luna',
      bookingId: 'bk-2',
      bookingCode: 'GG-4894',
      serviceName: 'Gentle Coat Brush & Nail Trim',
      dateLabel: 'Dec 02, 2026',
      caption: 'Detangled Persian coat with soft hypoallergenic oatmeal finish.',
      beforeAsset: 'assets/images/luna_before.jpg',
      afterAsset: 'assets/images/luna_after.jpg',
      isSampleData: true,
    ),
  ];
}
