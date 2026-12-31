import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../home/controllers/home_controller.dart';
import '../widgets/booking_status_widgets.dart';

/// Digital booking confirmation pass shown immediately after confirming a booking.
class BookingConfirmationScreen extends ConsumerWidget {
  const BookingConfirmationScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(homeControllerProvider).bookingById(bookingId);
    final colors = context.groomColors;

    if (booking == null) {
      return ResponsiveFrame(
        child: Scaffold(
          appBar: const AppTopBar(title: 'Booking Confirmation'),
          body: EmptyStateView(
            icon: Icons.receipt_long_outlined,
            title: 'Booking not found',
            message: 'View your appointments inside the Bookings tab.',
            actionLabel: 'View Bookings',
            onActionTap: () => context.go('/bookings'),
          ),
        ),
      );
    }

    return ResponsiveFrame(
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: colors.successTint,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.success.withValues(alpha: 0.35),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 40,
                    color: colors.success,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Booking Confirmed',
                textAlign: TextAlign.center,
                style: context.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Your grooming session is reserved. Present this booking pass on arrival.',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              AppAccentCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusPill(
                          label: booking.bookingCode,
                          tone: StatusTone.accent,
                        ),
                        const Spacer(),
                        BookingStatusBadge(status: booking.status),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      booking.serviceName,
                      style: context.textTheme.titleLarge?.copyWith(
                        color: AppColors.cream,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'For ${booking.petName} (${booking.petSizeLabel}) · ${booking.serviceMode}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.cream.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Divider(
                      height: 1,
                      color: AppColors.cream.withValues(alpha: 0.16),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _PassRow(
                      label: 'Date & Time',
                      value: '${booking.dateLabel} at ${booking.timeSlot}',
                    ),
                    _PassRow(
                      label: 'Duration',
                      value: '${booking.durationMinutes} min',
                    ),
                    _PassRow(
                      label: 'Address',
                      value: booking.displayAddress,
                    ),
                    if (booking.specialInstructions.isNotEmpty)
                      _PassRow(
                        label: 'Instructions',
                        value: booking.specialInstructions,
                      ),
                    if (booking.promoCode != null)
                      _PassRow(
                        label: 'Promo Used',
                        value: booking.promoCode!,
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Divider(
                      height: 1,
                      color: AppColors.cream.withValues(alpha: 0.16),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Text(
                          'Total Payable',
                          style: context.textTheme.labelLarge?.copyWith(
                            color: AppColors.cream,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${AppConstants.currencySymbol}${booking.price.toStringAsFixed(0)}',
                          style: context.textTheme.headlineSmall?.copyWith(
                            color: AppColors.brassLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              AppButton(
                label: 'Track Arrival (Simulated)',
                leadingIcon: Icons.location_on_outlined,
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: () => context.push('/bookings/${booking.id}/track'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'View Booking Details',
                variant: AppButtonVariant.outlined,
                isFullWidth: true,
                onPressed: () => context.push('/bookings/${booking.id}'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'View Bookings',
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: () => context.go('/bookings'),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Back to Home',
                variant: AppButtonVariant.ghost,
                isFullWidth: true,
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PassRow extends StatelessWidget {
  const _PassRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: AppColors.cream.withValues(alpha: 0.65),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.cream,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
