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
import '../controllers/addresses_controller.dart';

/// User Profile & Settings hub connecting edit profile, saved addresses,
/// notification preferences, theme switching, help, and about screens.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(onboardingControllerProvider);
    final homeState = ref.watch(homeControllerProvider);
    final addresses = ref.watch(addressesProvider);
    final themeMode = ref.watch(themeModeProvider);
    final unreadCount = ref.watch(notificationsProvider).unreadCount;
    final user = authState.user;
    final colors = context.groomColors;

    final themeIdx = switch (themeMode) {
      ThemeMode.light => 0,
      ThemeMode.dark => 1,
      ThemeMode.system => 2,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/profile/edit'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          AppAccentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusPill(
                      label:
                          (user?.isGuest ?? true) ? 'GUEST SESSION' : 'MEMBER',
                      tone: StatusTone.accent,
                    ),
                    const Spacer(),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.brassLight,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => context.push('/profile/edit'),
                      child: const Text('Edit'),
                    ),
                  ],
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

          // Appearance / Theme Switcher
          const SectionHeader(title: 'Appearance'),
          const SizedBox(height: AppSpacing.sm),
          AppSegmentedTabs(
            labels: const ['Light', 'Dark', 'System'],
            selectedIndex: themeIdx,
            onChanged: (i) {
              final next = switch (i) {
                0 => ThemeMode.light,
                1 => ThemeMode.dark,
                _ => ThemeMode.system,
              };
              ref.read(themeModeProvider.notifier).setMode(next);
            },
          ),
          const SizedBox(height: AppSpacing.xl),

          // Account Settings
          const SectionHeader(title: 'Account & Preferences'),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.person_outline_rounded,
                    color: colors.accent,
                  ),
                  title: const Text('Edit Profile'),
                  subtitle: Text(
                    user?.preferredArea ?? 'Indiranagar',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/profile/edit'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: colors.accent,
                  ),
                  title: const Text('Saved Addresses'),
                  subtitle: Text('${addresses.length} addresses saved'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/profile/addresses'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(
                    Icons.notifications_none_rounded,
                    color: colors.accent,
                  ),
                  title: const Text('Notification Preferences'),
                  subtitle: Text(
                    unreadCount == 0
                        ? 'All caught up'
                        : '$unreadCount unread alerts',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/notifications'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // GroomGo Features
          const SectionHeader(title: 'GroomGo Features'),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.pets_rounded, color: colors.accent),
                  title: const Text('My Pets'),
                  subtitle: Text('${homeState.pets.length} saved profiles'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/pets'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(
                    Icons.calendar_month_rounded,
                    color: colors.accent,
                  ),
                  title: const Text('Bookings'),
                  subtitle: Text(
                    '${homeState.allUpcomingBookings.length} upcoming visits',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/bookings'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading:
                      Icon(Icons.event_repeat_rounded, color: colors.accent),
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
                  leading: Icon(
                    Icons.photo_library_outlined,
                    color: colors.accent,
                  ),
                  title: const Text('Grooming Photos'),
                  subtitle: const Text('Before & after gallery'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/photos'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(Icons.badge_outlined, color: colors.accent),
                  title: const Text('Groomer Profiles'),
                  subtitle: const Text('Meet our sample specialists'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/groomers'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Support & About
          const SectionHeader(title: 'Support & About'),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.help_outline_rounded, color: colors.accent),
                  title: const Text('Help & Support'),
                  subtitle: const Text('FAQs & sample helpline'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/profile/help'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: colors.accent),
                  title: const Text('About GroomGo'),
                  subtitle: const Text('Version 1.0.0 & licenses'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/profile/about'),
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
