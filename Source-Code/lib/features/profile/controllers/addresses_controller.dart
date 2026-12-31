import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/saved_address.dart';

/// Manages saved service addresses persisted via SharedPreferences.
class AddressesController extends Notifier<List<SavedAddress>> {
  static const _storageKey = 'groomgo_addresses_v1';

  @override
  List<SavedAddress> build() {
    return const [
      SavedAddress(
        id: 'addr-1',
        label: 'Home',
        street: 'Flat 402, Palm Grove Residency, 12th Main',
        landmark: 'Near Indiranagar Metro',
        city: 'Bengaluru',
        pincode: '560038',
        isDefault: true,
      ),
      SavedAddress(
        id: 'addr-2',
        label: 'Parents Home',
        street: 'No. 18, 4th Cross, Koramangala 3rd Block',
        landmark: 'Opposite Community Park',
        city: 'Bengaluru',
        pincode: '560034',
        isDefault: false,
      ),
    ];
  }

  Future<void> hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final loaded = decoded
            .whereType<Map<String, dynamic>>()
            .map(SavedAddress.fromJson)
            .toList();
        if (loaded.isNotEmpty) {
          state = loaded;
        }
      }
    } catch (_) {
      // Fall back to default seeded addresses.
    }
  }

  SavedAddress? get defaultAddress {
    for (final addr in state) {
      if (addr.isDefault) return addr;
    }
    return state.isEmpty ? null : state.first;
  }

  SavedAddress addAddress({
    required String label,
    required String street,
    String landmark = '',
    required String city,
    required String pincode,
    bool makeDefault = false,
  }) {
    final shouldBeDefault = makeDefault || state.isEmpty;
    final created = SavedAddress(
      id: 'addr-${DateTime.now().microsecondsSinceEpoch}',
      label: label.trim(),
      street: street.trim(),
      landmark: landmark.trim(),
      city: city.trim(),
      pincode: pincode.trim(),
      isDefault: shouldBeDefault,
    );
    final updated = [
      created,
      ...state.map(
        (a) => shouldBeDefault ? a.copyWith(isDefault: false) : a,
      ),
    ];
    state = updated;
    _persist(updated);
    return created;
  }

  void updateAddress(SavedAddress edited) {
    final updated = state.map((a) {
      if (a.id == edited.id) return edited;
      return edited.isDefault ? a.copyWith(isDefault: false) : a;
    }).toList();
    state = updated;
    _persist(updated);
  }

  void setDefault(String id) {
    final updated =
        state.map((a) => a.copyWith(isDefault: a.id == id)).toList();
    state = updated;
    _persist(updated);
  }

  void removeAddress(String id) {
    final remaining = state.where((a) => a.id != id).toList();
    if (remaining.isNotEmpty && !remaining.any((a) => a.isDefault)) {
      remaining[0] = remaining[0].copyWith(isDefault: true);
    }
    state = remaining;
    _persist(remaining);
  }

  Future<void> _persist(List<SavedAddress> items) async {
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

final addressesProvider =
    NotifierProvider<AddressesController, List<SavedAddress>>(
  AddressesController.new,
);
