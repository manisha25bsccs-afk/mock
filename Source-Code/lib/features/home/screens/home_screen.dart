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

/// Main GroomGo Home Dashboard tab hosted inside [MainShellScaffold].
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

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
    final homeState = ref.watch(homeControllerProvider);
    final user = ref.watch(onboardingControllerProvider).user;
    final displayName = user?.name ?? 'Guest';
    final isDark = context.theme.brightness == Brightness.dark;
    final colors = context.groomColors;
    final upcoming = homeState.upcomingBookings;

    return Scaffold(
      appBar: AppTopBar(
        title: 'Hello, $displayName',
        subtitle: homeState.location,
        actions: [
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.sm,
          AppSpacing.pagePadding,
          AppSpacing.xxl,
        ),
        children: [
          Text(
            'Your pets are looking great today, $displayName.',
            style: context.textTheme.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          AppSearchBar(
            hint: 'Search pet salons, bath, nail trim...',
            onFilterTap: () => context.go('/schedule'),
          ),
          const SizedBox(height: AppSpacing.xl),

          const SectionHeader(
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

          const SectionHeader(title: 'Quick Actions'),
          const SizedBox(height: AppSpacing.md),
          QuickActionsGrid(
            actions: [
              QuickActionItem(
                label: 'Book Now',
                icon: Icons.content_cut_rounded,
                onTap: () => context.go('/schedule'),
              ),
              QuickActionItem(
                label: 'Add Pet',
                icon: Icons.add_circle_outline_rounded,
                onTap: () => _openAddPet(context, ref),
              ),
              QuickActionItem(
                label: 'My Pets',
                icon: Icons.pets_rounded,
                onTap: () => context.go('/pets'),
              ),
              QuickActionItem(
                label: 'Bookings',
                icon: Icons.calendar_month_rounded,
                onTap: () => context.go('/bookings'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),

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
                      onTap: () => context.push('/pets/${pet.id}'),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  AddPetCard(onTap: () => _openAddPet(context, ref)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          SectionHeader(
            title: 'Grooming Categories',
            subtitle: 'Filter upcoming visits & browse packages',
            actionLabel: 'All Packages',
            onActionTap: () => context.push('/packages'),
          ),
          const SizedBox(height: AppSpacing.md),
          GroomingCategoryStrip(
            categories: MockHomeData.categories,
            selectedId: homeState.selectedCategoryId,
            onSelected: (id) =>
                ref.read(homeControllerProvider.notifier).selectCategory(id),
          ),
          const SizedBox(height: AppSpacing.xxl),

          SectionHeader(
            title: 'Upcoming Bookings',
            subtitle: '${upcoming.length} scheduled',
            actionLabel: 'View all',
            onActionTap: () => context.go('/bookings'),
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
      ),
    );
  }
}
