import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/mock_groomers_data.dart';
import '../../../models/arrival_tracking.dart';
import '../../groomers/widgets/groomer_card.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/arrival_tracking_controller.dart';
import '../widgets/arrival_timeline.dart';
import '../widgets/simulated_map_view.dart';

/// Live-style groomer arrival tracking screen with clearly labelled simulation
/// controls, stylized city map, ETA banner, groomer card, and status timeline.
class ArrivalTrackingScreen extends ConsumerWidget {
  const ArrivalTrackingScreen({super.key, required this.bookingId});

  final String bookingId;

  void _copyPhone(BuildContext context, String phone) {
    Clipboard.setData(ClipboardData(text: phone));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sample phone copied: $phone')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(homeControllerProvider).bookingById(bookingId);
    final tracking = ref.watch(arrivalTrackingProvider(bookingId));
    final controller = ref.read(arrivalTrackingProvider(bookingId).notifier);
    final groomer = MockGroomersData.sampleGroomers.first;
    final colors = context.groomColors;

    final title = booking?.serviceName ?? 'Arrival Tracking';
    final destination =
        booking?.displayAddress ?? 'Indiranagar, Bengaluru (Sample)';

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Track Arrival',
          subtitle: booking != null
              ? '${booking.bookingCode} · Simulated'
              : 'Simulated Tracking',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go('/bookings'),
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
            // Prominent Simulation Disclaimer
            const SampleDataBanner(
              message:
                  'Simulated Tracking — Live GPS is not yet integrated. Map route, ETA, and status updates are simulated for demonstration.',
            ),
            const SizedBox(height: AppSpacing.lg),

            // ETA Summary Hero Banner
            AppAccentCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const StatusPill(
                        label: 'SIMULATION MODE',
                        tone: StatusTone.warning,
                        icon: Icons.science_outlined,
                      ),
                      const Spacer(),
                      Text(
                        tracking.distanceDisplay,
                        style: context.textTheme.labelMedium?.copyWith(
                          color: AppColors.cream.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tracking.stage.isLast
                                  ? 'Groomer Arrived'
                                  : 'ETA ${tracking.etaDisplay}',
                              style: context.textTheme.headlineMedium?.copyWith(
                                color: AppColors.cream,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              tracking.stage.subtitle,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: AppColors.cream.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${(tracking.routeProgress * 100).round()}%',
                        style: context.textTheme.headlineSmall?.copyWith(
                          color: AppColors.brassLight,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: AppRadii.full,
                    child: LinearProgressIndicator(
                      value: tracking.routeProgress,
                      minHeight: 7,
                      backgroundColor: AppColors.cream.withValues(alpha: 0.16),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        tracking.stage.isLast
                            ? colors.success
                            : AppColors.brassLight,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  Text(
                    '$title · ${tracking.lastUpdatedLabel}',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: AppColors.cream.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Simulated Map View
            SimulatedMapView(
              trackingState: tracking,
              destinationLabel: destination,
            ),
            const SizedBox(height: AppSpacing.md),

            // Simulation Playback Controls
            AppCard(
              variant: AppCardVariant.muted,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Simulation Controls',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: tracking.isPlaying ? 'Pause' : 'Play Live',
                          leadingIcon: tracking.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: AppButtonSize.small,
                          onPressed: controller.togglePlay,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppButton(
                          label: 'Next Stage',
                          variant: AppButtonVariant.outlined,
                          leadingIcon: Icons.skip_next_rounded,
                          size: AppButtonSize.small,
                          onPressed: tracking.stage.isLast
                              ? null
                              : controller.advanceStage,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton(
                        tooltip: 'Reset simulation',
                        icon: const Icon(Icons.restart_alt_rounded),
                        onPressed: controller.reset,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Assigned Sample Groomer Card
            SectionHeader(
              title: 'Assigned Groomer',
              subtitle: 'Sample specialist profile',
              actionLabel: 'View',
              onActionTap: () => context.push('/groomers/${groomer.id}'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              onTap: () => context.push('/groomers/${groomer.id}'),
              child: Row(
                children: [
                  GroomerAvatar(groomer: groomer, size: 54, isCircular: true),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.xs + 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              groomer.name,
                              style: context.textTheme.titleSmall,
                            ),
                            const StatusPill(
                              label: 'SAMPLE',
                              tone: StatusTone.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${groomer.role} · ${groomer.phone}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy sample phone',
                    icon: Icon(Icons.phone_outlined, color: colors.accent),
                    onPressed: () => _copyPhone(context, groomer.phone),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Interactive Status Timeline
            const SectionHeader(
              title: 'Arrival Status Timeline',
              subtitle: 'Tap any stage to jump in simulation',
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: ArrivalTimeline(
                currentStage: tracking.stage,
                onStageTap: (ArrivalStage stage) => controller.setStage(stage),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
