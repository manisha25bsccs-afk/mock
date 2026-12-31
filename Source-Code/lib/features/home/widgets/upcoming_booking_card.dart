import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_models.dart';

/// Card summarizing an upcoming pet grooming appointment.
class UpcomingBookingCard extends StatelessWidget {
  const UpcomingBookingCard({
    super.key,
    required this.booking,
    this.onTap,
  });

  final PetBooking booking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StatusPill(
                label: 'UPCOMING',
                tone: StatusTone.info,
                icon: Icons.event_available_rounded,
              ),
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
          Text(
            booking.serviceName,
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            'For ${booking.petName} · ${booking.studioName}',
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            children: [
              _MetaItem(
                icon: Icons.calendar_today_outlined,
                label: booking.dateLabel,
              ),
              _MetaItem(
                icon: Icons.schedule_rounded,
                label: '${booking.timeSlot} (${booking.durationMinutes} min)',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppIconSizes.xs, color: colors.accent),
        const SizedBox(width: AppSpacing.xs + 2),
        Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
