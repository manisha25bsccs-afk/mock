import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/grooming_models.dart';
import '../../../models/grooming_photo_set.dart';
import '../../../models/pet.dart';
import '../../home/controllers/home_controller.dart';
import '../../photos/controllers/grooming_photos_controller.dart';

/// Unified, read-only grooming history record combining session metadata,
/// associated [Pet] details, notes, and optional before-and-after photo set.
class GroomingHistoryRecord extends Equatable {
  const GroomingHistoryRecord({
    required this.id,
    required this.dateLabel,
    required this.packageName,
    required this.studioName,
    required this.stylistName,
    required this.price,
    required this.rating,
    required this.notes,
    required this.pet,
    this.bookingId,
    this.bookingCode,
    this.photoSet,
  });

  final String id;
  final String dateLabel;
  final String packageName;
  final String studioName;
  final String stylistName;
  final double price;
  final double rating;
  final String notes;
  final Pet pet;
  final String? bookingId;
  final String? bookingCode;
  final GroomingPhotoSet? photoSet;

  bool get hasPhotos => photoSet != null;

  @override
  List<Object?> get props => [
        id,
        dateLabel,
        packageName,
        studioName,
        stylistName,
        price,
        rating,
        notes,
        pet,
        bookingId,
        bookingCode,
        photoSet,
      ];
}

/// Derives a live, deduplicated Grooming History timeline across all pets,
/// completed bookings, and linked before-and-after photo sets.
final groomingHistoryProvider = Provider<List<GroomingHistoryRecord>>((ref) {
  final homeState = ref.watch(homeControllerProvider);
  final photoSets = ref.watch(groomingPhotosProvider);

  final records = <GroomingHistoryRecord>[];
  final matchedPhotoIds = <String>{};

  GroomingPhotoSet? findPhoto({
    required String petId,
    required String dateLabel,
    required String serviceName,
    String? bookingId,
  }) {
    if (bookingId != null) {
      for (final p in photoSets) {
        if (p.bookingId == bookingId && !matchedPhotoIds.contains(p.id)) {
          matchedPhotoIds.add(p.id);
          return p;
        }
      }
    }
    for (final p in photoSets) {
      if (p.petId == petId &&
          p.dateLabel == dateLabel &&
          !matchedPhotoIds.contains(p.id)) {
        matchedPhotoIds.add(p.id);
        return p;
      }
    }
    final serviceLower = serviceName.toLowerCase();
    for (final p in photoSets) {
      if (p.petId == petId &&
          (p.serviceName.toLowerCase().contains(serviceLower) ||
              serviceLower.contains(p.serviceName.toLowerCase())) &&
          !matchedPhotoIds.contains(p.id)) {
        matchedPhotoIds.add(p.id);
        return p;
      }
    }
    return null;
  }

  // 1. Pull every pet's grooming history entries
  final seenKeys = <String>{};
  for (final pet in homeState.pets) {
    for (final entry in pet.groomingHistory) {
      final photo = findPhoto(
        petId: pet.id,
        dateLabel: entry.dateLabel,
        serviceName: entry.serviceName,
      );
      final key =
          '${pet.id}|${entry.dateLabel.toLowerCase()}|${entry.serviceName.toLowerCase()}';
      seenKeys.add(key);
      records.add(
        GroomingHistoryRecord(
          id: entry.id,
          dateLabel: entry.dateLabel,
          packageName: entry.serviceName,
          studioName: entry.studioName,
          stylistName: entry.stylistName,
          price: entry.price,
          rating: entry.rating,
          notes: entry.notes,
          pet: pet,
          bookingId: photo?.bookingId,
          bookingCode: photo?.bookingCode,
          photoSet: photo,
        ),
      );
    }
  }

  // 2. Include any completed bookings not already mirrored in a pet's history
  for (final booking in homeState.bookings) {
    if (booking.status != BookingStatus.completed) continue;
    Pet? matchedPet;
    for (final p in homeState.pets) {
      if (p.name.toLowerCase() == booking.petName.toLowerCase()) {
        matchedPet = p;
        break;
      }
    }
    if (matchedPet == null) continue;
    final key =
        '${matchedPet.id}|${booking.dateLabel.toLowerCase()}|${booking.serviceName.toLowerCase()}';
    if (seenKeys.contains(key)) continue;

    final photo = findPhoto(
      petId: matchedPet.id,
      dateLabel: booking.dateLabel,
      serviceName: booking.serviceName,
      bookingId: booking.id,
    );
    records.add(
      GroomingHistoryRecord(
        id: 'bk-${booking.id}',
        dateLabel: booking.dateLabel,
        packageName: booking.serviceName,
        studioName: booking.studioName,
        stylistName: 'GroomGo Specialist',
        price: booking.price,
        rating: 5.0,
        notes: booking.specialInstructions,
        pet: matchedPet,
        bookingId: booking.id,
        bookingCode: booking.bookingCode,
        photoSet: photo,
      ),
    );
  }

  return records;
});
