import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_package.dart';
import '../../../models/pet.dart';
import '../controllers/packages_controller.dart';
import '../widgets/configure_package_sheet.dart';

/// Browse all 5 GroomGo grooming packages with live pet-size pricing,
/// species filters, quick price configuration, and booking links.
class PackagesScreen extends ConsumerWidget {
  const PackagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(packagesControllerProvider);
    final controller = ref.read(packagesControllerProvider.notifier);
    final items = state.filteredPackages;
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Grooming Packages',
          subtitle: '${items.length} curated packages',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
          ),
          actions: [
            IconButton(
              tooltip: 'Reset default prices',
              icon: const Icon(Icons.restart_alt_rounded),
              onPressed: () {
                controller.resetDefaults();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Restored default package prices.'),
                  ),
                );
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.lg,
            AppSpacing.pagePadding,
            AppSpacing.xxxl,
          ),
          children: [
            // Pet Size selector (live price calculation)
            const SectionHeader(
              title: 'Select Pet Size',
              subtitle: 'Prices update live across every package',
            ),
            const SizedBox(height: AppSpacing.md),
            AppSegmentedTabs(
              labels: [
                for (final size in PetSize.values)
                  size.surcharge == 0
                      ? size.label
                      : '${size.label} (+${AppConstants.currencySymbol}${size.surcharge.toInt()})',
              ],
              selectedIndex: PetSize.values.indexOf(state.selectedSize),
              onChanged: (i) => controller.selectSize(PetSize.values[i]),
            ),
            const SizedBox(height: AppSpacing.md),

            // Species Filter
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ChoiceChip(
                  label: Text('All (${state.packages.length})'),
                  selected: state.speciesFilter == null,
                  onSelected: (_) => controller.setSpeciesFilter(null),
                ),
                ChoiceChip(
                  label: const Text('Dogs'),
                  selected: state.speciesFilter == PetSpecies.dog,
                  onSelected: (_) =>
                      controller.setSpeciesFilter(PetSpecies.dog),
                ),
                ChoiceChip(
                  label: const Text('Cats'),
                  selected: state.speciesFilter == PetSpecies.cat,
                  onSelected: (_) =>
                      controller.setSpeciesFilter(PetSpecies.cat),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            for (var i = 0; i < items.length; i++) ...[
              _PackageCard(
                package: items[i],
                selectedSize: state.selectedSize,
                onTap: () => context.push('/packages/${items[i].id}'),
                onConfigure: () => showConfigurePackageSheet(
                  context,
                  package: items[i],
                  onSave: ({
                    required basePrice,
                    required durationMinutes,
                    required description,
                  }) {
                    controller.updatePackageDetails(
                      packageId: items[i].id,
                      basePrice: basePrice,
                      durationMinutes: durationMinutes,
                      description: description,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Updated ${items[i].name} pricing.'),
                      ),
                    );
                  },
                ),
                onBook: () =>
                    context.go('/schedule?packageId=${items[i].id}'),
              ),
              if (i < items.length - 1) const SizedBox(height: AppSpacing.md),
            ],
            const SizedBox(height: AppSpacing.md),
            Text(
              'Tap "Configure" on any package to customize its base price, duration, or description.',
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.selectedSize,
    required this.onTap,
    required this.onConfigure,
    required this.onBook,
  });

  final GroomingPackage package;
  final PetSize selectedSize;
  final VoidCallback onTap;
  final VoidCallback onConfigure;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    final price = package.priceForSize(selectedSize);

    return AppCard(
      variant: package.isPopular
          ? AppCardVariant.elevated
          : AppCardVariant.outlined,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.accentTint,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Icon(
                  package.icon,
                  color: colors.accent,
                  size: AppIconSizes.md + 2,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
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
                          package.name,
                          style: context.textTheme.titleMedium,
                        ),
                        if (package.isPopular)
                          const StatusPill(
                            label: 'POPULAR',
                            tone: StatusTone.accent,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      package.tagline,
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${AppConstants.currencySymbol}${price.toInt()}',
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${package.durationMinutes} min',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            package.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs,
            children: [
              StatusPill(
                label: '${package.includedServices.length} services included',
                tone: StatusTone.info,
              ),
              for (final tag in package.recommendedFor.take(2))
                StatusPill(label: tag, tone: StatusTone.neutral),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Configure',
                  variant: AppButtonVariant.outlined,
                  size: AppButtonSize.small,
                  leadingIcon: Icons.tune_rounded,
                  onPressed: onConfigure,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Book Package',
                  size: AppButtonSize.small,
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: onBook,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
