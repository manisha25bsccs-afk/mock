import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

/// About GroomGo screen displaying app version, features, and privacy note.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'About GroomGo',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/profile'),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            AppAccentCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.brass.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: const Icon(
                      Icons.content_cut_rounded,
                      color: AppColors.brassLight,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppConstants.appName,
                    style: context.textTheme.headlineLarge?.copyWith(
                      color: AppColors.cream,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppConstants.appTagline,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.cream.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      StatusPill(label: 'Version 1.0.0', tone: StatusTone.accent),
                      StatusPill(label: 'Flutter M3', tone: StatusTone.info),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: 'App Information'),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  const ListTile(
                    title: Text('Package ID'),
                    subtitle: Text(AppConstants.packageId),
                  ),
                  Divider(height: 1, color: colors.border),
                  const ListTile(
                    title: Text('Data Storage'),
                    subtitle: Text('Local-first via SharedPreferences (offline ready)'),
                  ),
                  Divider(height: 1, color: colors.border),
                  ListTile(
                    title: const Text('Open Source Licenses'),
                    subtitle: const Text('View Flutter & package licenses'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: AppConstants.appName,
                      applicationVersion: '1.0.0',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Built with care for pets and pet parents. Sample groomer profiles, photos, and GPS tracking are clearly labelled as demo data.',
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
