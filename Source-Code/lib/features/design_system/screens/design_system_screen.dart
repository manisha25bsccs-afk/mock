import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/widgets.dart';

/// Interactive showcase verifying every GroomGo Material 3 design system token
/// and reusable component in both light and dark modes.
class DesignSystemScreen extends ConsumerStatefulWidget {
  const DesignSystemScreen({super.key});

  @override
  ConsumerState<DesignSystemScreen> createState() => _DesignSystemScreenState();
}

class _DesignSystemScreenState extends ConsumerState<DesignSystemScreen> {
  int _navIndex = 0;
  int _segmentIndex = 0;
  bool _hasFilters = false;

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = context.theme.brightness == Brightness.dark;
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: AppConstants.appName,
          subtitle: 'Material 3 Design System',
          showDivider: true,
          actions: [
            IconButton(
              tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
              icon: Icon(
                themeMode == ThemeMode.dark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
              ),
              onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            // Brand Hero Card
            AppAccentCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.brass.withValues(alpha: 0.2),
                          borderRadius: AppRadii.button,
                        ),
                        child: const Icon(
                          Icons.content_cut_rounded,
                          color: AppColors.brassLight,
                          size: 26,
                        ),
                      ),
                      const Spacer(),
                      const StatusPill(
                        label: 'v1.0',
                        tone: StatusTone.accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppConstants.appName,
                    style: context.textTheme.displaySmall?.copyWith(
                      color: AppColors.cream,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppConstants.appTagline,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.cream.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Color Tokens
            const SectionHeader(
              title: 'Color Palette',
              subtitle: 'Warm charcoal, cream, champagne brass & semantic tones',
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _Swatch(label: 'Primary', color: context.colorScheme.primary),
                _Swatch(label: 'Accent', color: colors.accent),
                _Swatch(label: 'Surface', color: colors.surfaceMuted),
                _Swatch(label: 'Success', color: colors.success),
                _Swatch(label: 'Warning', color: colors.warning),
                _Swatch(label: 'Error', color: colors.error),
                _Swatch(label: 'Info', color: colors.info),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Typography
            const SectionHeader(title: 'Typography'),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Headline Medium', style: context.textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Title Large · Salon Name', style: context.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Body Large — Crisp spacing and balanced leading for comfortable mobile reading.',
                    style: context.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Body Small · 45 min · 1.2 km away',
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Buttons
            const SectionHeader(title: 'Buttons'),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppButton(
                    label: 'Book Appointment',
                    trailingIcon: Icons.arrow_forward_rounded,
                    isFullWidth: true,
                    onPressed: () {},
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      AppButton(
                        label: 'Brass',
                        variant: AppButtonVariant.brass,
                        size: AppButtonSize.small,
                        onPressed: () {},
                      ),
                      AppButton(
                        label: 'Secondary',
                        variant: AppButtonVariant.secondary,
                        size: AppButtonSize.small,
                        onPressed: () {},
                      ),
                      AppButton(
                        label: 'Outlined',
                        variant: AppButtonVariant.outlined,
                        size: AppButtonSize.small,
                        onPressed: () {},
                      ),
                      AppButton(
                        label: 'Ghost',
                        variant: AppButtonVariant.ghost,
                        size: AppButtonSize.small,
                        onPressed: () {},
                      ),
                      AppButton(
                        label: 'Cancel',
                        variant: AppButtonVariant.destructive,
                        size: AppButtonSize.small,
                        onPressed: () {},
                      ),
                      const AppButton(
                        label: 'Saving',
                        isLoading: true,
                        size: AppButtonSize.small,
                        onPressed: null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Cards & Badges
            const SectionHeader(
              title: 'Cards & Badges',
              actionLabel: 'See all',
              onActionTap: _noop,
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              variant: AppCardVariant.elevated,
              onTap: _noop,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Atelier Noir Studio',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const RatingBadge(rating: 4.9, reviewCount: 248),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Indiranagar · 1.2 km · Haircut, Beard & Facial',
                    style: context.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      StatusPill(
                        label: 'Open now',
                        tone: StatusTone.success,
                        icon: Icons.circle,
                      ),
                      StatusPill(label: 'Upcoming', tone: StatusTone.info),
                      StatusPill(label: 'Filling fast', tone: StatusTone.warning),
                      StatusPill(label: 'Cancelled', tone: StatusTone.error),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Inputs
            const SectionHeader(title: 'Inputs & Search'),
            const SizedBox(height: AppSpacing.md),
            AppSearchBar(
              hasActiveFilters: _hasFilters,
              onFilterTap: () => setState(() => _hasFilters = !_hasFilters),
            ),
            const SizedBox(height: AppSpacing.md),
            const AppTextField(
              label: 'Full Name',
              hint: 'Enter your name',
              prefixIcon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: AppSpacing.md),
            const AppTextField(
              label: 'Password',
              hint: 'Enter password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
            ),
            const SizedBox(height: AppSpacing.md),
            const AppTextField(
              label: 'Promo Code',
              hint: 'GROOM10',
              prefixIcon: Icons.local_offer_outlined,
              errorText: 'Example validation state',
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Navigation Components
            const SectionHeader(title: 'Segmented Tabs'),
            const SizedBox(height: AppSpacing.md),
            AppSegmentedTabs(
              labels: const ['Upcoming', 'Completed', 'Cancelled'],
              selectedIndex: _segmentIndex,
              onChanged: (index) => setState(() => _segmentIndex = index),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Empty State preview
            AppCard(
              variant: AppCardVariant.muted,
              padding: EdgeInsets.zero,
              child: EmptyStateView(
                icon: Icons.favorite_border_rounded,
                title: 'No saved salons yet',
                message: 'Tap the heart on any studio to keep it handy here.',
                actionLabel: 'Explore salons',
                onActionTap: _noop,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: _navIndex,
          onDestinationSelected: (index) => setState(() => _navIndex = index),
        ),
      ),
    );
  }
}

void _noop() {}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Container(
      width: 96,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.cardSurface,
        borderRadius: AppRadii.button,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(color: colors.border.withValues(alpha: 0.4)),
            ),
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
