import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/pet.dart';
import '../../home/controllers/home_controller.dart';
import '../widgets/pet_avatar.dart';

/// My Pets directory tab with search, species filter, create, edit, and delete.
class MyPetsScreen extends ConsumerStatefulWidget {
  const MyPetsScreen({super.key});

  @override
  ConsumerState<MyPetsScreen> createState() => _MyPetsScreenState();
}

class _MyPetsScreenState extends ConsumerState<MyPetsScreen> {
  String _searchQuery = '';
  PetSpecies? _speciesFilter; // null => All

  @override
  Widget build(BuildContext context) {
    final allPets = ref.watch(homeControllerProvider).pets;
    final query = _searchQuery.trim().toLowerCase();
    final filteredPets = allPets.where((pet) {
      if (_speciesFilter != null && pet.species != _speciesFilter) return false;
      if (query.isEmpty) return true;
      return pet.name.toLowerCase().contains(query) ||
          pet.breed.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppTopBar(
        title: 'My Pets',
        subtitle: '${allPets.length} saved profiles',
        showDivider: true,
        actions: [
          IconButton(
            tooltip: 'Add pet',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/pets/new'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.lg,
              AppSpacing.pagePadding,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSearchBar(
                  hint: 'Search by pet name or breed...',
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: Text('All (${allPets.length})'),
                      selected: _speciesFilter == null,
                      onSelected: (_) => setState(() => _speciesFilter = null),
                    ),
                    ChoiceChip(
                      label: const Text('Dogs'),
                      selected: _speciesFilter == PetSpecies.dog,
                      onSelected: (_) =>
                          setState(() => _speciesFilter = PetSpecies.dog),
                    ),
                    ChoiceChip(
                      label: const Text('Cats'),
                      selected: _speciesFilter == PetSpecies.cat,
                      onSelected: (_) =>
                          setState(() => _speciesFilter = PetSpecies.cat),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredPets.isEmpty
                ? EmptyStateView(
                    icon: Icons.pets_rounded,
                    title: allPets.isEmpty
                        ? 'No pets added yet'
                        : 'No matching pets',
                    message: allPets.isEmpty
                        ? 'Add your dog or cat profile to personalize grooming.'
                        : 'Try clearing the search or switching species filter.',
                    actionLabel: allPets.isEmpty ? 'Add Pet' : 'Show All Pets',
                    onActionTap: () {
                      if (allPets.isEmpty) {
                        context.push('/pets/new');
                      } else {
                        setState(() {
                          _speciesFilter = null;
                          _searchQuery = '';
                        });
                      }
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.pagePadding),
                    itemCount: filteredPets.length + 1,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      if (index == filteredPets.length) {
                        return AppButton(
                          label: 'Add New Pet',
                          variant: AppButtonVariant.outlined,
                          leadingIcon: Icons.add_rounded,
                          isFullWidth: true,
                          onPressed: () => context.push('/pets/new'),
                        );
                      }
                      final pet = filteredPets[index];

                      return AppCard(
                        onTap: () => context.push('/pets/${pet.id}'),
                        child: Row(
                          children: [
                            PetAvatar.fromPet(pet, size: 58),
                            const SizedBox(width: AppSpacing.md + 2),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pet.name,
                                    style: context.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${pet.breed} · ${pet.genderLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.xs + 2),
                                  Wrap(
                                    spacing: AppSpacing.xs + 2,
                                    runSpacing: AppSpacing.xs,
                                    children: [
                                      StatusPill(
                                        label:
                                            '${pet.ageLabel} · ${pet.weightKg.toStringAsFixed(1)} kg',
                                        tone: StatusTone.neutral,
                                      ),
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
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit ${pet.name}',
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: context.groomColors.textMuted,
                              ),
                              onPressed: () =>
                                  context.push('/pets/${pet.id}/edit'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
