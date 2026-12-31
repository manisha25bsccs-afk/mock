import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/recurring_schedule.dart';

/// Manages recurring grooming plans and next appointment reminders.
class RecurringSchedulesController extends Notifier<List<RecurringSchedule>> {
  static const _storageKey = 'groomgo_recurring_v1';

  @override
  List<RecurringSchedule> build() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      RecurringSchedule(
        id: 'rec-1',
        petId: 'pet-1',
        petName: 'Milo',
        packageId: 'full_grooming',
        packageName: 'Full Grooming',
        frequency: GroomingFrequency.every6Weeks,
        preferredDay: 'Saturday',
        preferredTimeSlot: '10:30 AM',
        nextAppointmentDate: today.add(const Duration(days: 5)),
        reminderEnabled: true,
        reminderDaysBefore: 2,
        isActive: true,
      ),
      RecurringSchedule(
        id: 'rec-2',
        petId: 'pet-2',
        petName: 'Luna',
        packageId: 'premium_spa',
        packageName: 'Premium Spa',
        frequency: GroomingFrequency.every4Weeks,
        preferredDay: 'Sunday',
        preferredTimeSlot: '04:00 PM',
        nextAppointmentDate: today.add(const Duration(days: 12)),
        reminderEnabled: true,
        reminderDaysBefore: 1,
        isActive: true,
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
        state = decoded
            .whereType<Map<String, dynamic>>()
            .map(RecurringSchedule.fromJson)
            .toList();
      }
    } catch (_) {
      // Fall back to default seeded schedules in restricted/test environments.
    }
  }

  List<RecurringSchedule> forPet(String petId) =>
      state.where((s) => s.petId == petId).toList();

  RecurringSchedule? get nearestActiveReminder {
    final active = state.where((s) => s.isActive && s.reminderEnabled).toList()
      ..sort(
        (a, b) => a.nextAppointmentDate.compareTo(b.nextAppointmentDate),
      );
    return active.isEmpty ? null : active.first;
  }

  RecurringSchedule addSchedule({
    required String petId,
    required String petName,
    required String packageId,
    required String packageName,
    required GroomingFrequency frequency,
    required String preferredDay,
    required String preferredTimeSlot,
    required DateTime nextAppointmentDate,
    bool reminderEnabled = true,
    int reminderDaysBefore = 2,
  }) {
    final created = RecurringSchedule(
      id: 'rec-${DateTime.now().microsecondsSinceEpoch}',
      petId: petId,
      petName: petName,
      packageId: packageId,
      packageName: packageName,
      frequency: frequency,
      preferredDay: preferredDay,
      preferredTimeSlot: preferredTimeSlot,
      nextAppointmentDate: nextAppointmentDate,
      reminderEnabled: reminderEnabled,
      reminderDaysBefore: reminderDaysBefore,
      isActive: true,
    );
    final updated = [created, ...state];
    state = updated;
    _persist(updated);
    return created;
  }

  void updateSchedule(RecurringSchedule updatedItem) {
    final updated = state
        .map((s) => s.id == updatedItem.id ? updatedItem : s)
        .toList();
    state = updated;
    _persist(updated);
  }

  void toggleActive(String id) {
    final updated = state
        .map((s) => s.id == id ? s.copyWith(isActive: !s.isActive) : s)
        .toList();
    state = updated;
    _persist(updated);
  }

  void toggleReminder(String id) {
    final updated = state
        .map(
          (s) => s.id == id
              ? s.copyWith(reminderEnabled: !s.reminderEnabled)
              : s,
        )
        .toList();
    state = updated;
    _persist(updated);
  }

  void markDoneAndAdvance(String id) {
    final updated = state
        .map((s) => s.id == id ? s.advanceToNextCycle() : s)
        .toList();
    state = updated;
    _persist(updated);
  }

  void removeSchedule(String id) {
    final updated = state.where((s) => s.id != id).toList();
    state = updated;
    _persist(updated);
  }

  Future<void> _persist(List<RecurringSchedule> items) async {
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

final recurringSchedulesProvider =
    NotifierProvider<RecurringSchedulesController, List<RecurringSchedule>>(
  RecurringSchedulesController.new,
);
