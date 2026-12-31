import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/groomer.dart';

/// Displays a groomer's bundled portrait photo with a styled initial fallback.
class GroomerAvatar extends StatelessWidget {
  const GroomerAvatar({
    super.key,
    required this.groomer,
    this.size = 64,
    this.isCircular = false,
  });

  final Groomer groomer;
  final double size;
  final bool isCircular;

  @override
  Widget build(BuildContext context) {
    final accent = Color(groomer.accentColorHex);
    final radius = isCircular
        ? BorderRadius.circular(size)
        : BorderRadius.circular(AppRadii.lg);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: radius,
        border: Border.all(
          color: accent.withValues(alpha: 0.38),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: groomer.photoAsset != null
          ? Image.asset(
              groomer.photoAsset!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _initialsFallback(context, accent),
            )
          : _initialsFallback(context, accent),
    );
  }

  Widget _initialsFallback(BuildContext context, Color accent) {
    return Center(
      child: Text(
        groomer.initials,
        style: context.textTheme.titleLarge?.copyWith(
          color: accent,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Prominent banner disclosing that groomer profiles use sample/demo data.
class SampleDataBanner extends StatelessWidget {
  const SampleDataBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.warningTint,
        borderRadius: AppRadii.card,
        border: Border.all(color: colors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: AppIconSizes.sm,
            color: colors.warning,
          ),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Text(
              message,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full groomer profile card with photo, name, experience, rating, contact info,
/// and a clear Sample Data indicator.
class GroomerCard extends StatelessWidget {
  const GroomerCard({
    super.key,
    required this.groomer,
    required this.onTap,
    this.onBookTap,
  });

  final Groomer groomer;
  final VoidCallback onTap;
  final VoidCallback? onBookTap;

  void _copy(BuildContext context, String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sample $label copied: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return AppCard(
      variant: AppCardVariant.elevated,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GroomerAvatar(groomer: groomer, size: 70),
              const SizedBox(width: AppSpacing.md + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.xs + 2,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          groomer.name,
                          style: context.textTheme.titleMedium,
                        ),
                        if (groomer.isSampleData)
                          const StatusPill(
                            label: 'SAMPLE',
                            tone: StatusTone.warning,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      groomer.role,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs + 2,
                      runSpacing: AppSpacing.xs,
                      children: [
                        RatingBadge(
                          rating: groomer.rating,
                          reviewCount: groomer.reviewCount,
                        ),
                        StatusPill(
                          label: groomer.experienceLabel,
                          tone: StatusTone.accent,
                          icon: Icons.workspace_premium_outlined,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs,
            children: [
              StatusPill(
                label: groomer.isAvailableToday
                    ? 'Available today'
                    : 'Next slot tomorrow',
                tone: groomer.isAvailableToday
                    ? StatusTone.success
                    : StatusTone.neutral,
                icon: Icons.circle,
              ),
              for (final spec in groomer.specialties.take(2))
                StatusPill(label: spec, tone: StatusTone.neutral),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: AppSpacing.md),

          // Contact Information
          _ContactLine(
            icon: Icons.phone_outlined,
            text: groomer.phone,
            onCopy: () => _copy(context, groomer.phone, 'phone'),
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          _ContactLine(
            icon: Icons.mail_outline_rounded,
            text: groomer.email,
            onCopy: () => _copy(context, groomer.email, 'email'),
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: AppIconSizes.xs + 1,
                color: colors.textMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  groomer.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall,
                ),
              ),
            ],
          ),

          if (onBookTap != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'View Profile',
                    variant: AppButtonVariant.outlined,
                    size: AppButtonSize.small,
                    onPressed: onTap,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Book With',
                    size: AppButtonSize.small,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: onBookTap,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact horizontal groomer preview card used on the Home Dashboard.
class GroomerCompactCard extends StatelessWidget {
  const GroomerCompactCard({
    super.key,
    required this.groomer,
    required this.onTap,
  });

  final Groomer groomer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return SizedBox(
      width: 224,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                GroomerAvatar(groomer: groomer, size: 48, isCircular: true),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        groomer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall,
                      ),
                      Text(
                        groomer.experienceLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs + 2,
              runSpacing: AppSpacing.xs,
              children: [
                RatingBadge(
                  rating: groomer.rating,
                  reviewCount: groomer.reviewCount,
                ),
                if (groomer.isSampleData)
                  const StatusPill(label: 'SAMPLE', tone: StatusTone.warning),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({
    required this.icon,
    required this.text,
    required this.onCopy,
  });

  final IconData icon;
  final String text;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Row(
      children: [
        Icon(icon, size: AppIconSizes.xs + 1, color: colors.accent),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurface,
            ),
          ),
        ),
        InkWell(
          borderRadius: AppRadii.full,
          onTap: onCopy,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              Icons.copy_rounded,
              size: 14,
              color: colors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}
