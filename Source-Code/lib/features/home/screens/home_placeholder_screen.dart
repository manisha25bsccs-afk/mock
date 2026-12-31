import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../onboarding/controllers/onboarding_controller.dart';

/// Temporary landing screen reached after login, registration, or guest entry
/// until the full Home/Explore/Bookings shell is implemented in M3–M5.
class HomePlaceholderScreen extends ConsumerWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final user = state.user;
    final colors = context.groomColors;
    final isDark = context.theme.brightness == Brightness.dark;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: AppConstants.appName,
          subtitle: user == null
              ? 'Ready to explore'
              : 'Welcome, ${user.name}',
          showDivider: true,
          actions: [
            IconButton(
              tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              ),
              onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              AppAccentCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusPill(
                      label: (user?.isGuest ?? true)
                          ? 'GUEST SESSION'
                          : 'SIGNED IN',
                      tone: StatusTone.accent,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      user == null ? 'Hello!' : 'Hello, ${user.name}',
                      style: context.textTheme.headlineMedium?.copyWith(
                        color: AppColors.cream,
                      ),
                    ),
                    if (user != null && user.email.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        user.email,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: AppColors.cream.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Onboarding and authentication are complete. The salon discovery and booking experience will plug in here next.',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.cream.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Open Design System Showcase',
                variant: AppButtonVariant.outlined,
                leadingIcon: Icons.palette_outlined,
                isFullWidth: true,
                onPressed: () => context.push('/design-system'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Replay Onboarding',
                variant: AppButtonVariant.secondary,
                leadingIcon: Icons.replay_rounded,
                isFullWidth: true,
                onPressed: () async {
                  await ref
                      .read(onboardingControllerProvider.notifier)
                      .resetOnboarding();
                  if (context.mounted) context.go('/onboarding');
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: 'Sign Out',
                variant: AppButtonVariant.ghost,
                leadingIcon: Icons.logout_rounded,
                isFullWidth: true,
                onPressed: () async {
                  await ref
                      .read(onboardingControllerProvider.notifier)
                      .signOut();
                  if (context.mounted) context.go('/welcome');
                },
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Demo session stored locally via SharedPreferences.',
                textAlign: TextAlign.center,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
