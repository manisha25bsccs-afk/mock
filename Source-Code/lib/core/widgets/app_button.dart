import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, brass, outlined, ghost, destructive }

enum AppButtonSize { small, medium, large }

/// Reusable editorial Material 3 button with variants, sizes, and loading state.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.isFullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool isFullWidth;

  double get _height => switch (size) {
        AppButtonSize.small => 38,
        AppButtonSize.medium => 48,
        AppButtonSize.large => 54,
      };

  EdgeInsets get _padding => switch (size) {
        AppButtonSize.small => const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
          ),
        AppButtonSize.medium => const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
          ),
        AppButtonSize.large => const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
          ),
      };

  double get _iconSize => switch (size) {
        AppButtonSize.small => 16,
        AppButtonSize.medium => 18,
        AppButtonSize.large => 20,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final colors = context.groomColors;
    final textStyle = switch (size) {
      AppButtonSize.small => context.textTheme.labelMedium,
      AppButtonSize.medium => context.textTheme.labelLarge,
      AppButtonSize.large => context.textTheme.titleSmall,
    };

    final (bg, fg, border) = switch (variant) {
      AppButtonVariant.primary => (
          scheme.primary,
          scheme.onPrimary,
          Colors.transparent,
        ),
      AppButtonVariant.secondary => (
          colors.surfaceMuted,
          scheme.onSurface,
          colors.border,
        ),
      AppButtonVariant.brass => (
          AppColors.brass,
          Colors.white,
          Colors.transparent,
        ),
      AppButtonVariant.outlined => (
          Colors.transparent,
          scheme.onSurface,
          colors.border,
        ),
      AppButtonVariant.ghost => (
          Colors.transparent,
          colors.accent,
          Colors.transparent,
        ),
      AppButtonVariant.destructive => (
          colors.error,
          Colors.white,
          Colors.transparent,
        ),
    };

    final effectiveOnPressed = isLoading ? null : onPressed;
    final isDisabled = effectiveOnPressed == null;
    final resolvedBg = isDisabled && variant != AppButtonVariant.ghost && variant != AppButtonVariant.outlined
        ? bg.withValues(alpha: 0.45)
        : bg;
    final resolvedFg = isDisabled && !isLoading ? fg.withValues(alpha: 0.5) : fg;

    final content = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: _iconSize,
            height: _iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: resolvedFg,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (leadingIcon != null) ...[
          Icon(leadingIcon, size: _iconSize, color: resolvedFg),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle?.copyWith(
              color: resolvedFg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (!isLoading && trailingIcon != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(trailingIcon, size: _iconSize, color: resolvedFg),
        ],
      ],
    );

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: _height,
      child: Material(
        color: resolvedBg,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.button,
          side: BorderSide(
            color: border == Colors.transparent
                ? Colors.transparent
                : isDisabled
                    ? border.withValues(alpha: 0.5)
                    : border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: effectiveOnPressed,
          child: Padding(
            padding: _padding,
            child: Center(widthFactor: isFullWidth ? null : 1, child: content),
          ),
        ),
      ),
    );
  }
}
