import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/mock_home_data.dart';
import '../../../models/grooming_models.dart';
import '../../onboarding/controllers/onboarding_controller.dart';
import '../controllers/home_controller.dart';
import '../widgets/category_strip.dart';
import '../widgets/pet_card.dart';
import '../widgets/promo_carousel.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/upcoming_booking_card.dart';

/// Main GroomGo Home Dashboard with pet cards, promotions, quick actions,
/// grooming categories, upcoming bookings, and 4-tab bottom navigation.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeControllerProvider);
    final authState = ref.watch(onboardingControllerProvider);
    final user = authState.user;
    final displayName = user?.name ?? 'Guest';
    final isDark = context.theme.brightness == Brightness.dark;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: homeState.activeTabIndex == 0
              ? 'Hello, $displayName'
              : switch (homeState.activeTabIndex) {
                  1 => 'Explore Services',
                  2 => 'Bookings',
                  _ => 'Profile',
                },
          subtitle: homeState.activeTabIndex == 0 ? homeState.location : null,
          showDivider: homeState.activeTabIndex != 0,
          actions: [
            if (homeState.activeTabIndex == 0)
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_none_rounded),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Milo has a grooming appointment tomorrow at 10:30 AM.',
                      ),
                    ),
                  );
                },
              ),
            IconButton(
              tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              ),
              onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
        body: IndexedStack(
          index: homeState.activeTabIndex,
          children: [
            _DashboardTab(
              homeState: homeState,
              displayName: displayName,
            ),
            _ExplorePlaceholderTab(
              onBackHome: () =>
                  ref.read(homeControllerProvider.notifier).setTabIndex(0),
            ),
            _BookingsTab(homeState: homeState),
            _ProfileTab(
              displayName: displayName,
              email: user?.email ?? 'guest@groomgo.app',
              isGuest: user?.isGuest ?? true,
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNavBar(
          currentIndex: homeState.activeTabIndex,
          onDestinationSelected: (index) =>
              ref.read(homeControllerProvider.notifier).setTabIndex(index),
        ),
      ),
    );
  }
}

class _DashboardTab extends ConsumerWidget {
  const _DashboardTab({
    required this.homeState,
    required this.displayName,
  });

  final HomeState homeState;
  final String displayName;

  void _openAddPet(BuildContext context, WidgetRef ref) {
    showAddPetSheet(
      context,
      onAdd: ({
        required name,
        required species,
        required breed,
        required ageLabel,
        required weightKg,
      }) {
        ref.read(homeControllerProvider.notifier).addPet(
              name: name,
              species: species,
              breed: breed,
              ageLabel: ageLabel,
              weightKg: weightKg,
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$name added to your pets!')),
        );
      },
    );
  }

  void _copyPromo(BuildContext context, PromoOffer promo) {
    Clipboard.setData(ClipboardData(text: promo.code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Promo code ${promo.code} copied!')),
    );
  }

  Future<void> _showBookingDetails(
    BuildContext context,
    WidgetRef ref,
    PetBooking booking,
  ) async {
    final cancel = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xs,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const StatusPill(label: 'UPCOMING', tone: StatusTone.info),
                const Spacer(),
                Text(
                  booking.bookingCode,
                  style: context.textTheme.labelMedium,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(booking.serviceName, style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'For ${booking.petName} · ${booking.studioName}',
              style: context.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              variant: AppCardVariant.muted,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${booking.dateLabel} · ${booking.timeSlot}',
                      style: context.textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    '${AppConstants.currencySymbol}${booking.price.toInt()}',
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Cancel Appointment',
              variant: AppButtonVariant.destructive,
              isFullWidth: true,
              onPressed: () => Navigator.of(sheetCtx).pop(true),
            ),
          ],
        ),
      ),
    );

    if (cancel == true && context.mounted) {
      ref.read(homeControllerProvider.notifier).cancelBooking(booking.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cancelled ${booking.bookingCode}.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = homeState.upcomingBookings;
    final colors = context.groomColors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.sm,
        AppSpacing.pagePadding,
        AppSpacing.xxl,
      ),
      children: [
        // Welcome subtitle banner
        Text(
          'Your pets are looking great today, $displayName.',
          style: context.textTheme.bodyMedium?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Quick Search
        AppSearchBar(
          hint: 'Search pet salons, bath, nail trim...',
          onFilterTap: () =>
              ref.read(homeControllerProvider.notifier).setTabIndex(1),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Promotions Carousel
        SectionHeader(
          title: 'Promotions & Offers',
          subtitle: 'Tap any offer to copy its code',
        ),
        const SizedBox(height: AppSpacing.md),
        PromoCarousel(
          promos: MockHomeData.promos,
          activeIndex: homeState.activePromoIndex,
          onPageChanged: (index) =>
              ref.read(homeControllerProvider.notifier).setPromoIndex(index),
          onApplyPromo: (promo) => _copyPromo(context, promo),
        ),
        const SizedBox(height: AppSpacing.xxl),

        // Quick Actions
        const SectionHeader(title: 'Quick Actions'),
        const SizedBox(height: AppSpacing.md),
        QuickActionsGrid(
          actions: [
            QuickActionItem(
              label: 'Book Now',
              icon: Icons.content_cut_rounded,
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Select a service or studio to start booking.'),
                ),
              ),
            ),
            QuickActionItem(
              label: 'Add Pet',
              icon: Icons.add_circle_outline_rounded,
              onTap: () => _openAddPet(context, ref),
            ),
            QuickActionItem(
              label: 'Services',
              icon: Icons.spa_outlined,
              onTap: () =>
                  ref.read(homeControllerProvider.notifier).setTabIndex(1),
            ),
            QuickActionItem(
              label: 'Bookings',
              icon: Icons.calendar_month_rounded,
              onTap: () =>
                  ref.read(homeControllerProvider.notifier).setTabIndex(2),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),

        // My Pets Carousel
        SectionHeader(
          title: 'My Pets',
          subtitle: '${homeState.pets.length} profiles saved',
          actionLabel: '+ Add',
          onActionTap: () => _openAddPet(context, ref),
        ),
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final pet in homeState.pets) ...[
                  PetCard(
                    pet: pet,
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${pet.name} · ${pet.nextDueLabel}'),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                AddPetCard(onTap: () => _openAddPet(context, ref)),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),

        // Grooming Categories
        const SectionHeader(
          title: 'Grooming Categories',
          subtitle: 'Filter upcoming visits & browse packages',
        ),
        const SizedBox(height: AppSpacing.md),
        GroomingCategoryStrip(
          categories: MockHomeData.categories,
          selectedId: homeState.selectedCategoryId,
          onSelected: (id) =>
              ref.read(homeControllerProvider.notifier).selectCategory(id),
        ),
        const SizedBox(height: AppSpacing.xxl),

        // Upcoming Bookings
        SectionHeader(
          title: 'Upcoming Bookings',
          subtitle: '${upcoming.length} scheduled',
          actionLabel: 'View all',
          onActionTap: () =>
              ref.read(homeControllerProvider.notifier).setTabIndex(2),
        ),
        const SizedBox(height: AppSpacing.md),
        if (upcoming.isEmpty)
          AppCard(
            variant: AppCardVariant.muted,
            padding: EdgeInsets.zero,
            child: EmptyStateView(
              icon: Icons.calendar_today_outlined,
              title: 'No matching bookings',
              message:
                  'Try selecting All categories or schedule your pet’s next groom.',
              actionLabel: 'Show all',
              onActionTap: () => ref
                  .read(homeControllerProvider.notifier)
                  .selectCategory('all'),
            ),
          )
        else
          for (var i = 0; i < upcoming.length; i++) ...[
            UpcomingBookingCard(
              booking: upcoming[i],
              onTap: () => _showBookingDetails(context, ref, upcoming[i]),
            ),
            if (i < upcoming.length - 1) const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }
}

class _ExplorePlaceholderTab extends StatelessWidget {
  const _ExplorePlaceholderTab({required this.onBackHome});

  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        const SectionHeader(
          title: 'Grooming Packages',
          subtitle: 'Curated care for dogs & cats',
        ),
        const SizedBox(height: AppSpacing.md),
        for (final cat in MockHomeData.categories.skip(1)) ...[
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.groomColors.accentTint,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Icon(cat.icon, color: context.groomColors.accent),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat.label, style: context.textTheme.titleSmall),
                      Text(cat.subtitle, style: context.textTheme.bodySmall),
                    ],
                  ),
                ),
                Text(
                  '${AppConstants.currencySymbol}${cat.startingPrice.toInt()}+',
                  style: context.textTheme.titleSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'Back to Dashboard',
          variant: AppButtonVariant.outlined,
          isFullWidth: true,
          onPressed: onBackHome,
        ),
      ],
    );
  }
}

class _BookingsTab extends ConsumerWidget {
  const _BookingsTab({required this.homeState});

  final HomeState homeState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = homeState.allUpcomingBookings;
    if (list.isEmpty) {
      return EmptyStateView(
        icon: Icons.event_busy_rounded,
        title: 'No upcoming bookings',
        message: 'When you schedule a grooming session, it will appear here.',
        actionLabel: 'Back to Home',
        onActionTap: () =>
            ref.read(homeControllerProvider.notifier).setTabIndex(0),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.xl),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => UpcomingBookingCard(
        booking: list[index],
      ),
    );
  }
}

class _ProfileTab extends ConsumerWidget {
  const _ProfileTab({
    required this.displayName,
    required this.email,
    required this.isGuest,
  });

  final String displayName;
  final String email;
  final bool isGuest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        AppAccentCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: isGuest ? 'GUEST SESSION' : 'MEMBER',
                tone: StatusTone.accent,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                displayName,
                style: context.textTheme.headlineSmall?.copyWith(
                  color: AppColors.cream,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                email,
                style: context.textTheme.bodySmall?.copyWith(
                  color: AppColors.cream.withValues(alpha: 0.78),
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
            await ref.read(onboardingControllerProvider.notifier).signOut();
            if (context.mounted) context.go('/welcome');
          },
        ),
      ],
    );
  }
}
