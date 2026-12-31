import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../models/grooming_models.dart';

/// Horizontal grooming category strip that filters bookings and services live.
class GroomingCategoryStrip extends StatelessWidget {
  const GroomingCategoryStrip({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  final List<GroomingCategory> categories;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return SizedBox(
      height: 102,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm + 2),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category.id == selectedId;

          return InkWell(
            borderRadius: AppRadii.card,
            onTap: () => onSelected(category.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 112,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: isSelected
                    ? context.colorScheme.primary
                    : colors.cardSurface,
                borderRadius: AppRadii.card,
                border: Border.all(
                  color:
                      isSelected ? context.colorScheme.primary : colors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    category.icon,
                    size: AppIconSizes.md,
                    color: isSelected
                        ? context.colorScheme.onPrimary
                        : colors.accent,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelMedium?.copyWith(
                          color: isSelected
                              ? context.colorScheme.onPrimary
                              : context.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        category.id == 'all'
                            ? category.subtitle
                            : 'From ${AppConstants.currencySymbol}${category.startingPrice.toInt()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: isSelected
                              ? context.colorScheme.onPrimary
                                  .withValues(alpha: 0.78)
                              : colors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
