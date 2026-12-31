import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../models/arrival_tracking.dart';

/// Interactive arrival status timeline highlighting completed, active, and
/// upcoming stages. Tapping any stage jumps the simulation to that milestone.
class ArrivalTimeline extends StatelessWidget {
  const ArrivalTimeline({
    super.key,
    required this.currentStage,
    required this.onStageTap,
  });

  final ArrivalStage currentStage;
  final ValueChanged<ArrivalStage> onStageTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    final activeIdx = ArrivalStage.values.indexOf(currentStage);

    return Column(
      children: [
        for (var i = 0; i < ArrivalStage.values.length; i++)
          Builder(
            builder: (context) {
              final stage = ArrivalStage.values[i];
              final isCompleted = i < activeIdx;
              final isActive = i == activeIdx;
              final isLast = i == ArrivalStage.values.length - 1;
              final dotColor = isCompleted
                  ? colors.success
                  : isActive
                      ? colors.accent
                      : colors.border;

              return InkWell(
                borderRadius: AppRadii.button,
                onTap: () => onStageTap(stage),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.xs,
                    horizontal: AppSpacing.xs,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: isCompleted || isActive
                                  ? dotColor
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: dotColor,
                                width: 2,
                              ),
                            ),
                            child: isCompleted
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  )
                                : isActive
                                    ? const Icon(
                                        Icons.circle,
                                        size: 8,
                                        color: Colors.white,
                                      )
                                    : null,
                          ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 30,
                              color:
                                  isCompleted ? colors.success : colors.border,
                            ),
                        ],
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      stage.label,
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(
                                        color: isActive || isCompleted
                                            ? context.colorScheme.onSurface
                                            : colors.textMuted,
                                        fontWeight: isActive
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    isActive
                                        ? 'Now'
                                        : isCompleted
                                            ? 'Done'
                                            : '~${stage.etaMinutes} min',
                                    style:
                                        context.textTheme.labelSmall?.copyWith(
                                      color: isActive
                                          ? colors.accent
                                          : isCompleted
                                              ? colors.success
                                              : colors.textMuted,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                stage.subtitle,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
