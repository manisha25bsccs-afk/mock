import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../controllers/onboarding_controller.dart';

/// Welcome landing screen offering Create Account, Sign In, or Guest entry.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.groomColors;
    final isDark = context.theme.brightness == Brightness.dark;

    return ResponsiveFrame(
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - AppSpacing.xxxl)
                        .clamp(0, double.infinity),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Header bar
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: context.colorScheme.primary,
                              borderRadius: AppRadii.button,
                            ),
                            child: Icon(
                              Icons.content_cut_rounded,
                              size: 20,
                              color: isDark
                                  ? AppColors.charcoal
                                  : AppColors.brassLight,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            AppConstants.appName,
                            style: context.textTheme.titleLarge,
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: isDark
                                ? 'Switch to light theme'
                                : 'Switch to dark theme',
                            icon: Icon(
                              isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                            ),
                            onPressed: () =>
                                ref.read(themeModeProvider.notifier).toggle(),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // Editorial Hero
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppAccentCard(
                            padding: const EdgeInsets.all(AppSpacing.xxl),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const StatusPill(
                                  label: 'SALON & GROOMING',
                                  tone: StatusTone.accent,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  'Look sharp.\nBook smarter.',
                                  style: context.textTheme.displaySmall?.copyWith(
                                    color: AppColors.cream,
                                    height: 1.12,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'Reserve trusted stylists, compare services, and walk straight into your chair — zero waiting.',
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    color:
                                        AppColors.cream.withValues(alpha: 0.78),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                const Row(
                                  children: [
                                    Expanded(
                                      child: _HeroStat(
                                        value: '4.9★',
                                        label: 'Avg rating',
                                      ),
                                    ),
                                    Expanded(
                                      child: _HeroStat(
                                        value: '30 sec',
                                        label: 'Fast booking',
                                      ),
                                    ),
                                    Expanded(
                                      child: _HeroStat(
                                        value: '10%',
                                        label: 'Off GROOM10',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      // Auth Actions
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppButton(
                            label: 'Create Account',
                            trailingIcon: Icons.arrow_forward_rounded,
                            isFullWidth: true,
                            size: AppButtonSize.large,
                            onPressed: () => context.push('/register'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppButton(
                            label: 'Sign In',
                            variant: AppButtonVariant.outlined,
                            isFullWidth: true,
                            size: AppButtonSize.large,
                            onPressed: () => context.push('/login'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppButton(
                            label: 'Continue as Guest',
                            variant: AppButtonVariant.ghost,
                            isFullWidth: true,
                            onPressed: () async {
                              await ref
                                  .read(onboardingControllerProvider.notifier)
                                  .continueAsGuest();
                              if (context.mounted) context.go('/home');
                            },
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'By continuing, you agree to GroomGo Terms & Privacy.',
                            textAlign: TextAlign.center,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colors.textMuted,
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
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: context.textTheme.titleMedium?.copyWith(
            color: AppColors.brassLight,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: AppColors.cream.withValues(alpha: 0.72),
          ),
        ),
      ],
    );
  }
}
