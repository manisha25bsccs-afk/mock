import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/pet.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/widgets/pet_card.dart';

/// My Pets directory tab with add, inspect, book, and remove actions.
class MyPetsScreen extends ConsumerWidget {
  const MyPetsScreen({super.key});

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
          SnackBar(content: Text('$name added to My Pets!')),
        );
      },
    );
  }

  Future<void> _showPetDetail(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
  ) async {
    final action = await showModalBottomSheet<String>(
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
            Text(pet.name, style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${pet.speciesLabel} · ${pet.breed} · ${pet.ageLabel} · ${pet.weightKg.toStringAsFixed(1)} kg',
              style: context.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            StatusPill(
              label: pet.nextDueLabel,
              tone: StatusTone.accent,
              icon: Icons.schedule_rounded,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Book Groom for ${pet.name}',
              trailingIcon: Icons.arrow_forward_rounded,
              isFullWidth: true,
              onPressed: () => Navigator.of(sheetCtx).pop('book'),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Remove Pet',
              variant: AppButtonVariant.ghost,
              isFullWidth: true,
              onPressed: () => Navigator.of(sheetCtx).pop('remove'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted || action == null) return;
    if (action == 'book') {
      context.go('/schedule');
    } else if (action == 'remove') {
      ref.read(homeControllerProvider.notifier).removePet(pet.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed ${pet.name}.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pets = ref.watch(homeControllerProvider).pets;

    return Scaffold(
      appBar: AppTopBar(
        title: 'My Pets',
        subtitle: '${pets.length} saved profiles',
        showDivider: true,
        actions: [
          IconButton(
            tooltip: 'Add pet',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _openAddPet(context, ref),
          ),
        ],
      ),
      body: pets.isEmpty
          ? EmptyStateView(
              icon: Icons.pets_rounded,
              title: 'No pets added yet',
              message: 'Add your dog or cat profile to personalize grooming.',
              actionLabel: 'Add Pet',
              onActionTap: () => _openAddPet(context, ref),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              itemCount: pets.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                if (index == pets.length) {
                  return AppButton(
                    label: 'Add Another Pet',
                    variant: AppButtonVariant.outlined,
                    leadingIcon: Icons.add_rounded,
                    isFullWidth: true,
                    onPressed: () => _openAddPet(context, ref),
                  );
                }
                final pet = pets[index];
                final accent = Color(pet.accentColorHex);

                return AppCard(
                  onTap: () => _showPetDetail(context, ref, pet),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border:
                              Border.all(color: accent.withValues(alpha: 0.35)),
                        ),
                        child: Center(
                          child: Text(
                            pet.initials,
                            style: context.textTheme.titleLarge?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(pet.name, style: context.textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              '${pet.breed} · ${pet.ageLabel} · ${pet.weightKg.toStringAsFixed(1)} kg',
                              style: context.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            StatusPill(
                              label: pet.nextDueLabel,
                              tone: pet.nextDueLabel
                                      .toLowerCase()
                                      .contains('caught up')
                                  ? StatusTone.success
                                  : StatusTone.accent,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: context.groomColors.textMuted,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
