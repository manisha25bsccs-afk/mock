import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_models.dart';

/// Swipeable editorial promotion banner carousel with code copy feedback.
class PromoCarousel extends StatelessWidget {
  const PromoCarousel({
    super.key,
    required this.promos,
    required this.activeIndex,
    required this.onPageChanged,
    required this.onApplyPromo,
  });

  final List<PromoOffer> promos;
  final int activeIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<PromoOffer> onApplyPromo;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 168,
          child: PageView.builder(
            itemCount: promos.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              final promo = promos[index];
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: AppAccentCard(
                  padding: const EdgeInsets.all(AppSpacing.lg + 2),
                  onTap: () => onApplyPromo(promo),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Flexible(
                            child: StatusPill(
                              label: 'OFFER',
                              tone: StatusTone.accent,
                            ),
                          ),
                          const Spacer(),
                          Flexible(
                            child: Text(
                              promo.validUntil,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: context.textTheme.labelSmall?.copyWith(
                                color: AppColors.cream.withValues(alpha: 0.72),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        promo.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleLarge?.copyWith(
                          color: AppColors.cream,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          promo.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: AppColors.cream.withValues(alpha: 0.78),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm + 2,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brass.withValues(alpha: 0.22),
                                borderRadius: AppRadii.full,
                                border: Border.all(
                                  color: AppColors.brassLight
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                'CODE: ${promo.code}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: AppColors.brassLight,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Copy',
                            style: context.textTheme.labelSmall?.copyWith(
                              color: AppColors.cream.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: AppIconSizes.xs,
                            color: AppColors.brassLight,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < promos.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == activeIndex ? 22 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == activeIndex ? colors.accent : colors.border,
                  borderRadius: AppRadii.full,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
