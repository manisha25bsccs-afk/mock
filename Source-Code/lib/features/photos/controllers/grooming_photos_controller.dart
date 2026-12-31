import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/mock_grooming_photos_data.dart';
import '../../../models/grooming_photo_set.dart';

/// Manages before-and-after grooming photo sets associated with pets & bookings.
class GroomingPhotosController extends Notifier<List<GroomingPhotoSet>> {
  static const _storageKey = 'groomgo_photos_v1';

  @override
  List<GroomingPhotoSet> build() => MockGroomingPhotosData.defaults;

  Future<void> hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final loaded = decoded
            .whereType<Map<String, dynamic>>()
            .map(GroomingPhotoSet.fromJson)
            .toList();
        state = loaded;
      }
    } catch (_) {
      // Keep default seeded gallery in test/restricted environments.
    }
  }

  GroomingPhotoSet? byId(String id) {
    for (final item in state) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<GroomingPhotoSet> forPet(String petId) =>
      state.where((item) => item.petId == petId).toList();

  List<GroomingPhotoSet> forBooking(String bookingId) =>
      state.where((item) => item.bookingId == bookingId).toList();

  GroomingPhotoSet addPhotoSet({
    required String petId,
    required String petName,
    String? bookingId,
    String? bookingCode,
    required String serviceName,
    required String dateLabel,
    String caption = '',
    String? beforeBase64,
    String? afterBase64,
  }) {
    final created = GroomingPhotoSet(
      id: 'ps-${DateTime.now().microsecondsSinceEpoch}',
      petId: petId,
      petName: petName,
      bookingId: bookingId,
      bookingCode: bookingCode,
      serviceName: serviceName.trim(),
      dateLabel: dateLabel,
      caption: caption.trim(),
      beforeBase64: beforeBase64,
      afterBase64: afterBase64,
      isSampleData: false,
    );
    final updated = [created, ...state];
    state = updated;
    _persist(updated);
    return created;
  }

  void updatePhotoSet(GroomingPhotoSet updatedSet) {
    final updated =
        state.map((p) => p.id == updatedSet.id ? updatedSet : p).toList();
    state = updated;
    _persist(updated);
  }

  void removePhotoSet(String id) {
    final updated = state.where((p) => p.id != id).toList();
    state = updated;
    _persist(updated);
  }

  Future<void> _persist(List<GroomingPhotoSet> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {
      // Ignore storage errors.
    }
  }
}

final groomingPhotosProvider =
    NotifierProvider<GroomingPhotosController, List<GroomingPhotoSet>>(
  GroomingPhotosController.new,
);
