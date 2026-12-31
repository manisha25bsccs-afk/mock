import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_models.dart';
import '../../home/controllers/home_controller.dart';
import '../../photos/controllers/grooming_photos_controller.dart';
import '../../photos/widgets/before_after_slider.dart';
import '../widgets/booking_status_widgets.dart';

/// Full booking detail page showing status timeline, complete receipt,
/// reschedule, mark completed, rebook, and reason-based cancellation.
class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(homeControllerProvider).bookingById(bookingId);
    final colors = context.groomColors;

    if (booking == null) {
      return ResponsiveFrame(
        child: Scaffold(
          appBar: AppTopBar(
            title: 'Booking Details',
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/bookings'),
            ),
          ),
          body: EmptyStateView(
            icon: Icons.event_busy_rounded,
            title: 'Booking not found',
            message: 'Return to Bookings to view all your appointments.',
            actionLabel: 'Go to Bookings',
            onActionTap: () => context.go('/bookings'),
          ),
        ),
      );
    }

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Booking Details',
          subtitle: booking.bookingCode,
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/bookings'),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.lg,
            AppSpacing.pagePadding,
            AppSpacing.xxxl,
          ),
          children: [
            // Hero summary card
            AppAccentCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      BookingStatusBadge(status: booking.status),
                      const Spacer(),
                      Text(
                        '${AppConstants.currencySymbol}${booking.price.toStringAsFixed(0)}',
                        style: context.textTheme.headlineSmall?.copyWith(
                          color: AppColors.brassLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    booking.serviceName,
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: AppColors.cream,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'For ${booking.petName} (${booking.petSizeLabel}) · ${booking.serviceMode}',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.cream.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Status Timeline
            const SectionHeader(
              title: 'Booking Status',
              subtitle: 'Live progress & history',
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(child: BookingTimeline(booking: booking)),
            const SizedBox(height: AppSpacing.xxl),

            // Full Appointment Details
            const SectionHeader(title: 'Appointment Summary'),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                children: [
                  _DetailRow(label: 'Booking Code', value: booking.bookingCode),
                  _DetailRow(label: 'Pet', value: booking.petName),
                  _DetailRow(label: 'Size Tier', value: booking.petSizeLabel),
                  _DetailRow(
                    label: 'Date',
                    value: booking.dateLabel,
                  ),
                  _DetailRow(
                    label: 'Time',
                    value: '${booking.timeSlot} (${booking.durationMinutes} min)',
                  ),
                  _DetailRow(label: 'Service Mode', value: booking.serviceMode),
                  _DetailRow(label: 'Location', value: booking.displayAddress),
                  if (booking.promoCode != null)
                    _DetailRow(label: 'Promo Code', value: booking.promoCode!),
                  if (booking.specialInstructions.isNotEmpty)
                    _DetailRow(
                      label: 'Instructions',
                      value: booking.specialInstructions,
                    ),
                  if (booking.status == BookingStatus.cancelled &&
                      booking.cancellationReason.isNotEmpty)
                    _DetailRow(
                      label: 'Cancel Reason',
                      value: booking.cancellationReason,
                      highlightError: true,
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            SectionHeader(
              title: 'Before & After Photos',
              subtitle: 'Transformations linked to ${booking.bookingCode}',
              actionLabel: '+ Upload',
              onActionTap: () =>
                  context.push('/photos/upload?bookingId=${booking.id}'),
            ),
            const SizedBox(height: AppSpacing.md),
            Builder(
              builder: (context) {
                final linkedPhotos = ref
                    .watch(groomingPhotosProvider)
                    .where((p) => p.bookingId == booking.id)
                    .toList();
                if (linkedPhotos.isEmpty) {
                  return AppCard(
                    variant: AppCardVariant.muted,
                    onTap: () => context
                        .push('/photos/upload?bookingId=${booking.id}'),
                    child: Row(
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: colors.accent),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'Tap to upload before & after photos for this visit.',
                            style: context.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final item in linkedPhotos) ...[
                      PhotoSetCard(
                        photoSet: item,
                        onTap: () => context.push('/photos/${item.id}'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Actions
            if (booking.status == BookingStatus.upcoming) ...[
              AppButton(
                label: 'Track Arrival (Simulated)',
                leadingIcon: Icons.location_on_outlined,
                isFullWidth: true,
                onPressed: () => context.push('/bookings/${booking.id}/track'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Reschedule Appointment',
                leadingIcon: Icons.edit_calendar_rounded,
                variant: AppButtonVariant.outlined,
                isFullWidth: true,
                onPressed: () => showRescheduleBookingSheet(
                  context,
                  booking: booking,
                  onSave: (newDate, newSlot) {
                    ref.read(homeControllerProvider.notifier).rescheduleBooking(
                          booking.id,
                          dateLabel: newDate,
                          timeSlot: newSlot,
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Rescheduled to $newDate at $newSlot.',
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Mark as Completed',
                variant: AppButtonVariant.brass,
                leadingIcon: Icons.check_circle_outline_rounded,
                isFullWidth: true,
                onPressed: () {
                  ref
                      .read(homeControllerProvider.notifier)
                      .completeBooking(booking.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content:
                          Text('Marked ${booking.bookingCode} completed.'),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Cancel Booking',
                variant: AppButtonVariant.destructive,
                leadingIcon: Icons.cancel_outlined,
                isFullWidth: true,
                onPressed: () async {
                  final reason = await showCancelBookingDialog(
                    context,
                    booking: booking,
                  );
                  if (reason != null && context.mounted) {
                    ref
                        .read(homeControllerProvider.notifier)
                        .cancelBooking(booking.id, reason: reason);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Cancelled ${booking.bookingCode}.'),
                      ),
                    );
                  }
                },
              ),
            ] else ...[
              AppButton(
                label: 'Book Again',
                trailingIcon: Icons.arrow_forward_rounded,
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: () =>
                    context.go('/schedule?packageId=${booking.categoryId}'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Back to Bookings',
                variant: AppButtonVariant.ghost,
                isFullWidth: true,
                onPressed: () => context.go('/bookings'),
              ),
            ],
            if (booking.status == BookingStatus.cancelled) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.errorTint,
                  borderRadius: AppRadii.card,
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: colors.error, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'This appointment was cancelled and moved to your history.',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.highlightError = false,
  });

  final String label;
  final String value;
  final bool highlightError;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: context.textTheme.labelMedium?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: context.textTheme.bodySmall?.copyWith(
                color: highlightError
                    ? colors.error
                    : context.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
