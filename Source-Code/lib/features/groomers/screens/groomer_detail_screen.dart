import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/mock_groomers_data.dart';
import '../widgets/groomer_card.dart';

/// Detailed profile screen for an individual groomer specialist.
class GroomerDetailScreen extends StatelessWidget {
  const GroomerDetailScreen({super.key, required this.groomerId});

  final String groomerId;

  void _copy(BuildContext context, String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sample $label copied: $value')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groomer = MockGroomersData.byId(groomerId);
    final colors = context.groomColors;

    if (groomer == null) {
      return ResponsiveFrame(
        child: Scaffold(
          appBar: AppTopBar(
            title: 'Groomer Profile',
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/groomers'),
            ),
          ),
          body: EmptyStateView(
            icon: Icons.person_off_outlined,
            title: 'Groomer not found',
            message: 'Return to Groomer Profiles to browse available specialists.',
            actionLabel: 'View Groomers',
            onActionTap: () => context.go('/groomers'),
          ),
        ),
      );
    }

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: groomer.name,
          subtitle: groomer.isSampleData ? 'Sample Profile' : groomer.role,
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/groomers'),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.lg,
            AppSpacing.pagePadding,
            AppSpacing.xxxl,
          ),
          children: [
            if (groomer.isSampleData) ...[
              const SampleDataBanner(
                message: MockGroomersData.sampleDisclaimer,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Hero card
            AppAccentCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Row(
                children: [
                  GroomerAvatar(groomer: groomer, size: 84, isCircular: true),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.xs + 2,
                          runSpacing: AppSpacing.xs,
                          children: [
                            if (groomer.isSampleData)
                              const StatusPill(
                                label: 'SAMPLE DATA',
                                tone: StatusTone.warning,
                              ),
                            StatusPill(
                              label: groomer.isAvailableToday
                                  ? 'Available today'
                                  : 'Tomorrow',
                              tone: groomer.isAvailableToday
                                  ? StatusTone.success
                                  : StatusTone.neutral,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          groomer.name,
                          style: context.textTheme.headlineSmall?.copyWith(
                            color: AppColors.cream,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          groomer.role,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: AppColors.cream.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Key Metrics
            Row(
              children: [
                Expanded(
                  child: _StatBox(
                    value: '${groomer.experienceYears} yrs',
                    label: 'Experience',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _StatBox(
                    value: '${groomer.rating.toStringAsFixed(1)}★',
                    label: '${groomer.reviewCount} reviews',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _StatBox(
                    value: '${groomer.completedGrooms}+',
                    label: 'Grooms',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // About & Availability
            const SectionHeader(title: 'About'),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    groomer.bio,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  StatusPill(
                    label: groomer.availabilityLabel,
                    tone: StatusTone.info,
                    icon: Icons.schedule_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Specialties & Certifications
            const SectionHeader(title: 'Specialties & Certifications'),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final spec in groomer.specialties)
                        StatusPill(label: spec, tone: StatusTone.accent),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Divider(height: 1, color: colors.border),
                  const SizedBox(height: AppSpacing.md),
                  for (final cert in groomer.certifications)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs + 2),
                      child: Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 18,
                            color: colors.success,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              cert,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: context.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Contact Information
            const SectionHeader(
              title: 'Contact Information',
              subtitle: 'Fictional sample contact details for demo use',
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.phone_outlined, color: colors.accent),
                    title: Text(groomer.phone),
                    subtitle: const Text('Sample phone · tap to copy'),
                    trailing: const Icon(Icons.copy_rounded, size: 18),
                    onTap: () => _copy(context, groomer.phone, 'phone'),
                  ),
                  Divider(height: 1, color: colors.border),
                  ListTile(
                    leading:
                        Icon(Icons.mail_outline_rounded, color: colors.accent),
                    title: Text(groomer.email),
                    subtitle: const Text('Sample email · tap to copy'),
                    trailing: const Icon(Icons.copy_rounded, size: 18),
                    onTap: () => _copy(context, groomer.email, 'email'),
                  ),
                  Divider(height: 1, color: colors.border),
                  ListTile(
                    leading:
                        Icon(Icons.location_on_outlined, color: colors.accent),
                    title: Text(groomer.location),
                    subtitle: const Text('Service area'),
                  ),
                ],
              ),
            ),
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
            child: AppButton(
              label: 'Book With ${groomer.name.split(' ').first}',
              trailingIcon: Icons.arrow_forward_rounded,
              isFullWidth: true,
              size: AppButtonSize.large,
              onPressed: () => context.go('/schedule'),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.groomColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
