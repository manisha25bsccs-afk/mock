import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum AppCardVariant { outlined, muted, elevated }

/// Reusable editorial surface card with consistent borders and tap handling.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.outlined,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.borderRadius,
  });

  final Widget child;
  final AppCardVariant variant;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    final radius = borderRadius ?? AppRadii.card;
    final isDark = context.theme.brightness == Brightness.dark;

    final (bg, borderColor, shadows) = switch (variant) {
      AppCardVariant.outlined => (
          colors.cardSurface,
          colors.border,
          const <BoxShadow>[],
        ),
      AppCardVariant.muted => (
          colors.surfaceMuted,
          Colors.transparent,
          const <BoxShadow>[],
        ),
      AppCardVariant.elevated => (
          colors.cardSurface,
          colors.border.withValues(alpha: 0.6),
          [
            BoxShadow(
              color: isDark
                  ? const Color(0x45000000)
                  : const Color(0x121C1917),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: borderColor == Colors.transparent
            ? null
            : Border.all(color: borderColor),
        boxShadow: shadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}

/// Highlight hero card with an editorial charcoal/brass gradient.
class AppAccentCard extends StatelessWidget {
  const AppAccentCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.gradient,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final LinearGradient? gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    final resolvedGradient = gradient ?? colors.heroGradient;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: resolvedGradient,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(
          color: AppColors.brass.withValues(alpha: 0.25),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}

enum StatusTone { success, warning, error, info, accent, neutral }

/// Compact status pill badge for booking states, open/closed indicators, and tags.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    final (bg, fg) = switch (tone) {
      StatusTone.success => (colors.successTint, colors.success),
      StatusTone.warning => (colors.warningTint, colors.warning),
      StatusTone.error => (colors.errorTint, colors.error),
      StatusTone.info => (colors.infoTint, colors.info),
      StatusTone.accent => (colors.accentTint, colors.accent),
      StatusTone.neutral => (colors.surfaceMuted, colors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs + 1,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppIconSizes.xs - 1, color: fg),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Star rating chip used across salon cards, detail pages, and stylist profiles.
class RatingBadge extends StatelessWidget {
  const RatingBadge({
    super.key,
    required this.rating,
    this.reviewCount,
  });

  final double rating;
  final int? reviewCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.accentTint,
        borderRadius: AppRadii.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: AppIconSizes.xs,
            color: colors.accent,
          ),
          const SizedBox(width: AppSpacing.xxs + 1),
          Text(
            rating.toStringAsFixed(1),
            style: context.textTheme.labelSmall?.copyWith(
              color: context.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (reviewCount != null) ...[
            const SizedBox(width: AppSpacing.xxs + 1),
            Text(
              '($reviewCount)',
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
