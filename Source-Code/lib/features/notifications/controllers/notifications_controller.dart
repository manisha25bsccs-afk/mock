import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/app_notification.dart';
import '../../../models/grooming_models.dart';
import '../../../models/recurring_schedule.dart';

class NotificationsState extends Equatable {
  const NotificationsState({
    required this.items,
    this.preferences = const NotificationPreferences(),
  });

  final List<AppNotification> items;
  final NotificationPreferences preferences;

  int get unreadCount => items.where((n) => !n.isRead).length;

  List<AppNotification> filterBy(NotificationCategory? category) {
    if (category == null) return items;
    return items.where((n) => n.category == category).toList();
  }

  NotificationsState copyWith({
    List<AppNotification>? items,
    NotificationPreferences? preferences,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      preferences: preferences ?? this.preferences,
    );
  }

  @override
  List<Object?> get props => [items, preferences];
}

/// Manages local notifications & user preferences for upcoming appointments,
/// booking confirmations, and recurring grooming schedules.
class NotificationsController extends Notifier<NotificationsState> {
  static const _itemsStorageKey = 'groomgo_notifications_v1';
  static const _prefsStorageKey = 'groomgo_notification_prefs_v1';

  @override
  NotificationsState build() {
    return const NotificationsState(
      items: [
        AppNotification(
          id: 'ntf-1',
          title: 'Upcoming Appointment Reminder',
          body:
              'Milo’s Signature Full Groom is scheduled for Tomorrow, Jan 1 at 10:30 AM (PawSpa Atelier).',
          category: NotificationCategory.appointment,
          timestampLabel: '10m ago',
          scheduledForLabel: 'Tomorrow, Jan 1 · 10:30 AM',
          isRead: false,
          routeTarget: '/bookings/bk-1',
          relatedCode: 'GG-4821',
        ),
        AppNotification(
          id: 'ntf-2',
          title: 'Booking Confirmed',
          body:
              'Your booking GG-4894 for Luna (Gentle Coat Brush & Nail Trim) is confirmed for Sat, Jan 3 at 04:00 PM.',
          category: NotificationCategory.bookingConfirmation,
          timestampLabel: '2h ago',
          isRead: false,
          routeTarget: '/bookings/bk-2',
          relatedCode: 'GG-4894',
        ),
        AppNotification(
          id: 'ntf-3',
          title: 'Recurring Grooming Reminder',
          body:
              'Milo’s 6-week Full Grooming cycle is coming up soon. Reserve your preferred Saturday 10:30 AM slot.',
          category: NotificationCategory.recurringSchedule,
          timestampLabel: '1d ago',
          scheduledForLabel: '2 days before next cycle',
          isRead: true,
          routeTarget: '/recurring',
        ),
      ],
    );
  }

  Future<void> hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var nextItems = state.items;
      var nextPrefs = state.preferences;

      final rawItems = prefs.getString(_itemsStorageKey);
      if (rawItems != null && rawItems.isNotEmpty) {
        final decoded = jsonDecode(rawItems);
        if (decoded is List) {
          nextItems = decoded
              .whereType<Map<String, dynamic>>()
              .map(AppNotification.fromJson)
              .toList();
        }
      }

      final rawPrefs = prefs.getString(_prefsStorageKey);
      if (rawPrefs != null && rawPrefs.isNotEmpty) {
        final decoded = jsonDecode(rawPrefs);
        if (decoded is Map<String, dynamic>) {
          nextPrefs = NotificationPreferences.fromJson(decoded);
        }
      }

      state = state.copyWith(items: nextItems, preferences: nextPrefs);
    } catch (_) {
      // Fall back to seeded notifications in test/restricted environments.
    }
  }

  /// Dispatches a local booking confirmation notification if enabled.
  AppNotification? notifyBookingConfirmed(PetBooking booking) {
    if (!state.preferences.confirmationsEnabled) return null;
    final item = AppNotification(
      id: 'ntf-conf-${DateTime.now().microsecondsSinceEpoch}',
      title: 'Booking Confirmed · ${booking.bookingCode}',
      body:
          '${booking.petName} is booked for ${booking.serviceName} on ${booking.dateLabel} at ${booking.timeSlot} (${booking.serviceMode}).',
      category: NotificationCategory.bookingConfirmation,
      timestampLabel: 'Just now',
      isRead: false,
      routeTarget: '/bookings/${booking.id}',
      relatedCode: booking.bookingCode,
    );
    _prepend(item);
    return item;
  }

  /// Schedules a reminder for an upcoming grooming appointment if enabled.
  AppNotification? scheduleAppointmentReminder(PetBooking booking) {
    if (!state.preferences.appointmentsEnabled) return null;
    final item = AppNotification(
      id: 'ntf-appt-${booking.id}',
      title: 'Upcoming Visit: ${booking.petName}',
      body:
          'Reminder: ${booking.serviceName} on ${booking.dateLabel} at ${booking.timeSlot}. Address: ${booking.displayAddress}.',
      category: NotificationCategory.appointment,
      timestampLabel: 'Scheduled',
      scheduledForLabel: '${booking.dateLabel} · ${booking.timeSlot}',
      isRead: false,
      routeTarget: '/bookings/${booking.id}',
      relatedCode: booking.bookingCode,
    );
    final deduped = state.items.where((n) => n.id != item.id).toList();
    final updated = [item, ...deduped];
    state = state.copyWith(items: updated);
    _persistItems(updated);
    return item;
  }

  /// Creates or updates a local reminder tied to a recurring schedule.
  AppNotification? syncRecurringReminder(RecurringSchedule schedule) {
    if (!state.preferences.recurringEnabled ||
        !schedule.isActive ||
        !schedule.reminderEnabled) {
      return null;
    }
    final item = AppNotification(
      id: 'ntf-rec-${schedule.id}',
      title: 'Recurring Plan: ${schedule.petName}',
      body:
          '${schedule.packageName} (${schedule.frequency.label}) is next due on ${schedule.formattedNextDate} at ${schedule.preferredTimeSlot}.',
      category: NotificationCategory.recurringSchedule,
      timestampLabel: 'Scheduled',
      scheduledForLabel: schedule.reminderSummary,
      isRead: false,
      routeTarget: '/recurring',
    );
    final deduped = state.items.where((n) => n.id != item.id).toList();
    final updated = [item, ...deduped];
    state = state.copyWith(items: updated);
    _persistItems(updated);
    return item;
  }

  void sendTestNotification(NotificationCategory category) {
    final (title, body, route) = switch (category) {
      NotificationCategory.appointment => (
          'Test Appointment Reminder',
          'Milo has a sample grooming visit scheduled tomorrow at 10:30 AM.',
          '/bookings/bk-1',
        ),
      NotificationCategory.bookingConfirmation => (
          'Test Booking Confirmation',
          'Sample booking GG-TEST has been confirmed successfully.',
          '/bookings',
        ),
      NotificationCategory.recurringSchedule => (
          'Test Recurring Reminder',
          'Your pet’s monthly grooming plan is ready to schedule.',
          '/recurring',
        ),
    };
    _prepend(
      AppNotification(
        id: 'ntf-test-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        body: body,
        category: category,
        timestampLabel: 'Just now',
        isRead: false,
        routeTarget: route,
      ),
    );
  }

  void markAsRead(String id) {
    final updated = state.items
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    state = state.copyWith(items: updated);
    _persistItems(updated);
  }

  void markAllAsRead() {
    final updated = state.items.map((n) => n.copyWith(isRead: true)).toList();
    state = state.copyWith(items: updated);
    _persistItems(updated);
  }

  void dismiss(String id) {
    final updated = state.items.where((n) => n.id != id).toList();
    state = state.copyWith(items: updated);
    _persistItems(updated);
  }

  void clearAll() {
    state = state.copyWith(items: const []);
    _persistItems(const []);
  }

  void updatePreferences(NotificationPreferences preferences) {
    state = state.copyWith(preferences: preferences);
    _persistPrefs(preferences);
  }

  void _prepend(AppNotification item) {
    final updated = [item, ...state.items];
    state = state.copyWith(items: updated);
    _persistItems(updated);
  }

  Future<void> _persistItems(List<AppNotification> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _itemsStorageKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {
      // Ignore storage errors.
    }
  }

  Future<void> _persistPrefs(NotificationPreferences preferences) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsStorageKey,
        jsonEncode(preferences.toJson()),
      );
    } catch (_) {
      // Ignore storage errors.
    }
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsController, NotificationsState>(
  NotificationsController.new,
);
