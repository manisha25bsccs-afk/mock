import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/app_notification.dart';
import '../controllers/notifications_controller.dart';

/// Local Notification Center for upcoming appointments, booking confirmations,
/// and recurring grooming schedule reminders.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  NotificationCategory? _selectedCategory; // null => All

  void _openPreferencesSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _NotificationPreferencesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsProvider);
    final controller = ref.read(notificationsProvider.notifier);
    final filtered = state.filterBy(_selectedCategory);
    final unread = state.unreadCount;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Notifications',
          subtitle: unread == 0 ? 'All caught up' : '$unread unread',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
          ),
          actions: [
            if (unread > 0)
              IconButton(
                tooltip: 'Mark all read',
                icon: const Icon(Icons.done_all_rounded),
                onPressed: () {
                  controller.markAllAsRead();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Marked all notifications as read.'),
                    ),
                  );
                },
              ),
            IconButton(
              tooltip: 'Notification settings',
              icon: const Icon(Icons.tune_rounded),
              onPressed: _openPreferencesSheet,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.lg,
                AppSpacing.pagePadding,
                AppSpacing.sm,
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ChoiceChip(
                        label: Text('All (${state.items.length})'),
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                    ),
                    for (final category in NotificationCategory.values)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: ChoiceChip(
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.notifications_none_rounded,
                      title: 'No notifications here',
                      message:
                          'Booking confirmations, appointment reminders, and recurring alerts will appear here.',
                      actionLabel: _selectedCategory == null
                          ? 'Notification Settings'
                          : 'Show All',
                      onActionTap: () {
                        if (_selectedCategory != null) {
                          setState(() => _selectedCategory = null);
                        } else {
                          _openPreferencesSheet();
                        }
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.pagePadding),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return Dismissible(
                          key: ValueKey(item.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                            ),
                            decoration: BoxDecoration(
                              color: context.groomColors.errorTint,
                              borderRadius: AppRadii.card,
                            ),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              color: context.groomColors.error,
                            ),
                          ),
                          onDismissed: (_) => controller.dismiss(item.id),
                          child: _NotificationTile(
                            notification: item,
                            onTap: () {
                              controller.markAsRead(item.id);
                              final target = item.routeTarget;
                              if (target != null && target.isNotEmpty) {
                                context.push(target);
                              }
                            },
                            onDismiss: () => controller.dismiss(item.id),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  StatusTone get _tone => switch (notification.category) {
        NotificationCategory.appointment => StatusTone.info,
        NotificationCategory.bookingConfirmation => StatusTone.success,
        NotificationCategory.recurringSchedule => StatusTone.accent,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return AppCard(
      variant: notification.isRead
          ? AppCardVariant.outlined
          : AppCardVariant.elevated,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: switch (notification.category) {
                NotificationCategory.appointment => colors.infoTint,
                NotificationCategory.bookingConfirmation => colors.successTint,
                NotificationCategory.recurringSchedule => colors.accentTint,
              },
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(
              notification.category.icon,
              size: AppIconSizes.md - 2,
              color: switch (notification.category) {
                NotificationCategory.appointment => colors.info,
                NotificationCategory.bookingConfirmation => colors.success,
                NotificationCategory.recurringSchedule => colors.accent,
              },
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusPill(
                      label: notification.category.label,
                      tone: _tone,
                    ),
                    const Spacer(),
                    if (!notification.isRead)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(right: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: colors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    Text(
                      notification.timestampLabel,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  notification.title,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: notification.isRead
                        ? FontWeight.w600
                        : FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  notification.body,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                if (notification.isScheduledReminder) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: colors.accent,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          notification.scheduledForLabel!,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'Dismiss notification',
            icon: Icon(
              Icons.close_rounded,
              size: 18,
              color: colors.textMuted,
            ),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}

class _NotificationPreferencesSheet extends ConsumerWidget {
  const _NotificationPreferencesSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationsProvider);
    final prefs = state.preferences;
    final controller = ref.read(notificationsProvider.notifier);
    final colors = context.groomColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Notification Preferences',
              style: context.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Local in-app notifications saved on this device.',
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Upcoming Appointments'),
              subtitle: const Text('Reminders before scheduled visits'),
              value: prefs.appointmentsEnabled,
              onChanged: (v) => controller.updatePreferences(
                prefs.copyWith(appointmentsEnabled: v),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Booking Confirmations'),
              subtitle: const Text('Instant receipt alerts after booking'),
              value: prefs.confirmationsEnabled,
              onChanged: (v) => controller.updatePreferences(
                prefs.copyWith(confirmationsEnabled: v),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Recurring Schedules'),
              subtitle: const Text('Pre-cycle reminders for saved plans'),
              value: prefs.recurringEnabled,
              onChanged: (v) => controller.updatePreferences(
                prefs.copyWith(recurringEnabled: v),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Quiet Hours (10 PM – 8 AM)'),
              subtitle: const Text('Hold non-urgent reminders overnight'),
              value: prefs.quietHoursEnabled,
              onChanged: (v) => controller.updatePreferences(
                prefs.copyWith(quietHoursEnabled: v),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Send Test Local Notification',
              style: context.textTheme.labelMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final category in NotificationCategory.values)
                  ActionChip(
                    avatar: Icon(category.icon, size: 16),
                    label: Text(category.label),
                    onPressed: () {
                      controller.sendTestNotification(category);
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Sent test ${category.label.toLowerCase()} notification.',
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
            if (state.items.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Clear All Notifications',
                variant: AppButtonVariant.ghost,
                isFullWidth: true,
                onPressed: () {
                  controller.clearAll();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
