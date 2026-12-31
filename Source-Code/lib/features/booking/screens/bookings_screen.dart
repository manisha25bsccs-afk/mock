import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_models.dart';
import '../../home/controllers/home_controller.dart';

/// Bookings management tab with Upcoming, Completed, and Cancelled views.
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  int _selectedSegment = 0;

  BookingStatus get _activeStatus => switch (_selectedSegment) {
        0 => BookingStatus.upcoming,
        1 => BookingStatus.completed,
        _ => BookingStatus.cancelled,
      };

  Future<void> _showBookingActions(PetBooking booking) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xs,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _StatusBadge(status: booking.status),
                const Spacer(),
                Text(
                  booking.bookingCode,
                  style: context.textTheme.labelMedium,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(booking.serviceName, style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'For ${booking.petName} (${booking.petSizeLabel}) · ${booking.serviceMode}',
              style: context.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              booking.displayAddress,
              style: context.textTheme.bodySmall,
            ),
            if (booking.specialInstructions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm + 2),
                decoration: BoxDecoration(
                  color: context.groomColors.accentTint,
                  borderRadius: AppRadii.button,
                ),
                child: Text(
                  'Instructions: ${booking.specialInstructions}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              variant: AppCardVariant.muted,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${booking.dateLabel} · ${booking.timeSlot}',
                      style: context.textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    '${AppConstants.currencySymbol}${booking.price.toInt()}',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (booking.status == BookingStatus.upcoming) ...[
              AppButton(
                label: 'Mark Completed',
                variant: AppButtonVariant.brass,
                isFullWidth: true,
                onPressed: () => Navigator.of(sheetCtx).pop('complete'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Cancel Appointment',
                variant: AppButtonVariant.destructive,
                isFullWidth: true,
                onPressed: () => Navigator.of(sheetCtx).pop('cancel'),
              ),
            ] else
              AppButton(
                label: 'Book Again',
                isFullWidth: true,
                onPressed: () => Navigator.of(sheetCtx).pop('rebook'),
              ),
          ],
        ),
      ),
    );

    if (!mounted || action == null) return;
    if (action == 'cancel') {
      ref.read(homeControllerProvider.notifier).cancelBooking(booking.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cancelled ${booking.bookingCode}.')),
      );
    } else if (action == 'complete') {
      ref.read(homeControllerProvider.notifier).completeBooking(booking.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Marked ${booking.bookingCode} completed.')),
      );
    } else if (action == 'rebook') {
      context.go('/schedule');
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeControllerProvider);
    final items = homeState.bookingsByStatus(_activeStatus);

    return Scaffold(
      appBar: AppTopBar(
        title: 'Bookings',
        subtitle: '${homeState.allUpcomingBookings.length} upcoming',
        showDivider: true,
        actions: [
          IconButton(
            tooltip: 'Schedule new booking',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.go('/schedule'),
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
            child: AppSegmentedTabs(
              labels: const ['Upcoming', 'Completed', 'Cancelled'],
              selectedIndex: _selectedSegment,
              onChanged: (i) => setState(() => _selectedSegment = i),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyStateView(
                    icon: switch (_activeStatus) {
                      BookingStatus.upcoming => Icons.event_available_rounded,
                      BookingStatus.completed => Icons.history_rounded,
                      BookingStatus.cancelled => Icons.event_busy_rounded,
                    },
                    title: switch (_activeStatus) {
                      BookingStatus.upcoming => 'No upcoming bookings',
                      BookingStatus.completed => 'No completed visits yet',
                      BookingStatus.cancelled => 'No cancelled bookings',
                    },
                    message: _activeStatus == BookingStatus.upcoming
                        ? 'Book a bath, trim, or spa session for your pet.'
                        : 'Appointments with this status will show up here.',
                    actionLabel: 'Schedule now',
                    onActionTap: () => context.go('/schedule'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.pagePadding),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final booking = items[index];
                      return _BookingRowCard(
                        booking: booking,
                        onTap: () => _showBookingActions(booking),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _BookingRowCard extends StatelessWidget {
  const _BookingRowCard({required this.booking, required this.onTap});

  final PetBooking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _StatusBadge(status: booking.status),
              const SizedBox(width: AppSpacing.sm),
              Text(
                booking.bookingCode,
                style: context.textTheme.labelSmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const Spacer(),
              Text(
                '${AppConstants.currencySymbol}${booking.price.toInt()}',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(booking.serviceName, style: context.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            'For ${booking.petName} · ${booking.studioName}',
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: AppIconSizes.xs,
                    color: colors.accent,
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Text(booking.dateLabel, style: context.textTheme.labelMedium),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: AppIconSizes.xs,
                    color: colors.accent,
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Text(
                    '${booking.timeSlot} (${booking.durationMinutes} min)',
                    style: context.textTheme.labelMedium,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      BookingStatus.upcoming => const StatusPill(
          label: 'UPCOMING',
          tone: StatusTone.info,
          icon: Icons.event_available_rounded,
        ),
      BookingStatus.completed => const StatusPill(
          label: 'COMPLETED',
          tone: StatusTone.success,
          icon: Icons.check_circle_outline_rounded,
        ),
      BookingStatus.cancelled => const StatusPill(
          label: 'CANCELLED',
          tone: StatusTone.error,
          icon: Icons.cancel_outlined,
        ),
    };
  }
}
