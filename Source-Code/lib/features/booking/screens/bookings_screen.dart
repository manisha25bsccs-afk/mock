import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_models.dart';
import '../../home/controllers/home_controller.dart';
import '../widgets/booking_status_widgets.dart';

/// Booking management & history tab with live search, status tabs, quick
/// cancellation with reason dialog, and navigation to full booking details.
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  int _selectedSegment = 0;
  String _searchQuery = '';

  BookingStatus get _activeStatus => switch (_selectedSegment) {
        0 => BookingStatus.upcoming,
        1 => BookingStatus.completed,
        _ => BookingStatus.cancelled,
      };

  Future<void> _handleQuickCancel(PetBooking booking) async {
    final reason = await showCancelBookingDialog(context, booking: booking);
    if (reason == null || !mounted) return;
    ref
        .read(homeControllerProvider.notifier)
        .cancelBooking(booking.id, reason: reason);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Cancelled ${booking.bookingCode}.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeControllerProvider);
    final query = _searchQuery.trim().toLowerCase();
    final items = homeState.bookingsByStatus(_activeStatus).where((b) {
      if (query.isEmpty) return true;
      return b.bookingCode.toLowerCase().contains(query) ||
          b.petName.toLowerCase().contains(query) ||
          b.serviceName.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppTopBar(
        title: 'Bookings',
        subtitle: '${homeState.allUpcomingBookings.length} upcoming',
        showDivider: true,
        actions: [
          IconButton(
            tooltip: 'Grooming history',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push('/history'),
          ),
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
            child: Column(
              children: [
                AppSearchBar(
                  hint: 'Search by code, pet or service...',
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
                const SizedBox(height: AppSpacing.md),
                AppSegmentedTabs(
                  labels: const ['Upcoming', 'Completed', 'Cancelled'],
                  selectedIndex: _selectedSegment,
                  onChanged: (i) => setState(() => _selectedSegment = i),
                ),
              ],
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
                    title: query.isNotEmpty
                        ? 'No matching bookings'
                        : switch (_activeStatus) {
                            BookingStatus.upcoming => 'No upcoming bookings',
                            BookingStatus.completed => 'No completed visits yet',
                            BookingStatus.cancelled => 'No cancelled bookings',
                          },
                    message: query.isNotEmpty
                        ? 'Try another booking code, pet name, or service.'
                        : _activeStatus == BookingStatus.upcoming
                            ? 'Book a bath, trim, or spa session for your pet.'
                            : 'Appointments with this status will show up here.',
                    actionLabel:
                        query.isNotEmpty ? 'Clear Search' : 'Schedule now',
                    onActionTap: () {
                      if (query.isNotEmpty) {
                        setState(() => _searchQuery = '');
                      } else {
                        context.go('/schedule');
                      }
                    },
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
                        onTap: () => context.push('/bookings/${booking.id}'),
                        onQuickCancel: booking.status == BookingStatus.upcoming
                            ? () => _handleQuickCancel(booking)
                            : null,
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
  const _BookingRowCard({
    required this.booking,
    required this.onTap,
    this.onQuickCancel,
  });

  final PetBooking booking;
  final VoidCallback onTap;
  final VoidCallback? onQuickCancel;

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
              BookingStatusBadge(status: booking.status),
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
          if (booking.status == BookingStatus.cancelled &&
              booking.cancellationReason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs + 2),
            Text(
              'Reason: ${booking.cancellationReason}',
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.spaceBetween,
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
          if (onQuickCancel != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Track',
                    leadingIcon: Icons.location_on_outlined,
                    size: AppButtonSize.small,
                    onPressed: () => context.push('/bookings/${booking.id}/track'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Details',
                    variant: AppButtonVariant.outlined,
                    size: AppButtonSize.small,
                    onPressed: onTap,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppButton(
                  label: 'Cancel',
                  variant: AppButtonVariant.ghost,
                  size: AppButtonSize.small,
                  onPressed: onQuickCancel,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
