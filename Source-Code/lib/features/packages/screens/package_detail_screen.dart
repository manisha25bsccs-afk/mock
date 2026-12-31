import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_package.dart';
import '../controllers/packages_controller.dart';
import '../widgets/configure_package_sheet.dart';

/// Detailed view for a single GroomGo grooming package with included checklist,
/// live size-tier pricing table, and configurable base price editor.
class PackageDetailScreen extends ConsumerWidget {
  const PackageDetailScreen({super.key, required this.packageId});

  final String packageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(packagesControllerProvider);
    final controller = ref.read(packagesControllerProvider.notifier);
    final package = state.packageById(packageId);
    final colors = context.groomColors;

    if (package == null) {
      return ResponsiveFrame(
        child: Scaffold(
          appBar: AppTopBar(
            title: 'Package Details',
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/packages'),
            ),
          ),
          body: EmptyStateView(
            icon: Icons.spa_outlined,
            title: 'Package not found',
            message: 'Return to Packages to view all grooming options.',
            actionLabel: 'View Packages',
            onActionTap: () => context.go('/packages'),
          ),
        ),
      );
    }

    final activePrice = package.priceForSize(state.selectedSize);

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: package.name,
          subtitle: '${package.durationMinutes} min session',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/packages'),
          ),
          actions: [
            IconButton(
              tooltip: 'Configure price',
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => showConfigurePackageSheet(
                context,
                package: package,
                onSave: ({
                  required basePrice,
                  required durationMinutes,
                  required description,
                }) {
                  controller.updatePackageDetails(
                    packageId: package.id,
                    basePrice: basePrice,
                    durationMinutes: durationMinutes,
                    description: description,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Updated ${package.name}!')),
                  );
                },
              ),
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
            // Editorial Hero Banner
            AppAccentCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.brass.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Icon(
                          package.icon,
                          color: AppColors.brassLight,
                          size: 28,
                        ),
                      ),
                      const Spacer(),
                      if (package.isPopular)
                        const StatusPill(
                          label: 'POPULAR',
                          tone: StatusTone.accent,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    package.name,
                    style: context.textTheme.headlineLarge?.copyWith(
                      color: AppColors.cream,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    package.tagline,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.cream.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${AppConstants.currencySymbol}${activePrice.toInt()}',
                        style: context.textTheme.displaySmall?.copyWith(
                          color: AppColors.brassLight,
                        ),
                      ),
                      Text(
                        'for ${state.selectedSize.label} · ${package.durationMinutes} min',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: AppColors.cream.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Overview
            const SectionHeader(title: 'About this Package'),
            const SizedBox(height: AppSpacing.sm),
            Text(
              package.description,
              style: context.textTheme.bodyLarge?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final rec in package.recommendedFor)
                  StatusPill(label: rec, tone: StatusTone.neutral),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Configurable Pricing Table
            SectionHeader(
              title: 'Configurable Pricing',
              subtitle: 'Tap any size tier to preview, or edit base price',
              actionLabel: 'Edit Price',
              onActionTap: () => showConfigurePackageSheet(
                context,
                package: package,
                onSave: ({
                  required basePrice,
                  required durationMinutes,
                  required description,
                }) {
                  controller.updatePackageDetails(
                    packageId: package.id,
                    basePrice: basePrice,
                    durationMinutes: durationMinutes,
                    description: description,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Updated ${package.name}!')),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < PetSize.values.length; i++) ...[
                    Builder(
                      builder: (context) {
                        final size = PetSize.values[i];
                        final selected = size == state.selectedSize;
                        final price = package.priceForSize(size);
                        return ListTile(
                          selected: selected,
                          onTap: () => controller.selectSize(size),
                          leading: Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: selected ? colors.accent : colors.textMuted,
                          ),
                          title: Text('${size.label} Pet'),
                          subtitle: Text(size.rangeLabel),
                          trailing: Text(
                            '${AppConstants.currencySymbol}${price.toInt()}',
                            style: context.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: selected
                                  ? colors.accent
                                  : context.colorScheme.onSurface,
                            ),
                          ),
                        );
                      },
                    ),
                    if (i < PetSize.values.length - 1)
                      Divider(height: 1, color: colors.border),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Included Services Checklist
            SectionHeader(
              title: "What's Included",
              subtitle: '${package.includedServices.length} steps',
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                children: [
                  for (var i = 0; i < package.includedServices.length; i++) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: colors.success,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            package.includedServices[i],
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: context.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (i < package.includedServices.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
            if (package.coatNote.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                variant: AppCardVariant.muted,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 18, color: colors.accent),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        package.coatNote,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.md,
              AppSpacing.pagePadding,
              AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: colors.cardSurface,
              border: Border(top: BorderSide(color: colors.border)),
            ),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.selectedSize.label,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    Text(
                      '${AppConstants.currencySymbol}${activePrice.toInt()}',
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: AppButton(
                    label: 'Book ${package.name}',
                    trailingIcon: Icons.arrow_forward_rounded,
                    isFullWidth: true,
                    size: AppButtonSize.large,
                    onPressed: () =>
                        context.go('/schedule?packageId=${package.id}'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
