import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../home/controllers/home_controller.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../onboarding/controllers/onboarding_controller.dart';

/// Profile & settings tab connected to app theme, onboarding, and shell routes.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(onboardingControllerProvider);
    final homeState = ref.watch(homeControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final unreadCount = ref.watch(notificationsProvider).unreadCount;
    final user = authState.user;
    final colors = context.groomColors;

    return Scaffold(
      appBar: const AppTopBar(
        title: 'Profile',
        subtitle: 'Account & preferences',
        showDivider: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          AppAccentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusPill(
                  label: (user?.isGuest ?? true) ? 'GUEST SESSION' : 'MEMBER',
                  tone: StatusTone.accent,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  user?.name ?? 'Guest',
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: AppColors.cream,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user?.email ?? 'guest@groomgo.app',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.cream.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: _StatPill(
                        value: '${homeState.pets.length}',
                        label: 'Pets',
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _StatPill(
                        value: '${homeState.allUpcomingBookings.length}',
                        label: 'Upcoming',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: Text(
                    themeMode == ThemeMode.dark
                        ? 'Warm charcoal theme enabled'
                        : 'Editorial cream theme enabled',
                  ),
                  secondary: Icon(
                    themeMode == ThemeMode.dark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: colors.accent,
                  ),
                  value: themeMode == ThemeMode.dark,
                  onChanged: (_) =>
                      ref.read(themeModeProvider.notifier).toggle(),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(Icons.pets_rounded, color: colors.accent),
                  title: const Text('My Pets'),
                  subtitle: Text('${homeState.pets.length} saved profiles'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/pets'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading:
                      Icon(Icons.calendar_month_rounded, color: colors.accent),
                  title: const Text('Bookings'),
                  subtitle: Text(
                    '${homeState.allUpcomingBookings.length} upcoming visits',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/bookings'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(Icons.badge_outlined, color: colors.accent),
                  title: const Text('Groomer Profiles'),
                  subtitle: const Text('Meet our sample specialists'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/groomers'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(
                    Icons.notifications_none_rounded,
                    color: colors.accent,
                  ),
                  title: const Text('Notifications'),
                  subtitle: Text(
                    unreadCount == 0
                        ? 'All caught up'
                        : '$unreadCount unread alerts',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/notifications'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(Icons.event_repeat_rounded, color: colors.accent),
                  title: const Text('Recurring Schedules'),
                  subtitle: const Text('Breed plans & reminders'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/recurring'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(Icons.history_rounded, color: colors.accent),
                  title: const Text('Grooming History'),
                  subtitle: const Text('Past visits, notes & photos'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/history'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(Icons.photo_library_outlined, color: colors.accent),
                  title: const Text('Grooming Photos'),
                  subtitle: const Text('Before & after gallery'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/photos'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(Icons.palette_outlined, color: colors.accent),
                  title: const Text('Design System Showcase'),
                  subtitle: const Text('Colors, typography & components'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/design-system'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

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
              await ref.read(onboardingControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/welcome');
            },
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.cream.withValues(alpha: 0.10),
        borderRadius: AppRadii.button,
      ),
      child: Row(
        children: [
          Text(
            value,
            style: context.textTheme.titleMedium?.copyWith(
              color: AppColors.brassLight,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: AppColors.cream,
            ),
          ),
        ],
      ),
    );
  }
}
