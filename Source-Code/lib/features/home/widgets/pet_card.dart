import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/pet.dart';

/// Tactile pet profile card displayed inside the My Pets carousel.
class PetCard extends StatelessWidget {
  const PetCard({
    super.key,
    required this.pet,
    this.onTap,
  });

  final Pet pet;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    final accent = Color(pet.accentColorHex);
    final isCaughtUp = pet.nextDueLabel.toLowerCase().contains('caught up');

    return SizedBox(
      width: 244,
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    border: Border.all(color: accent.withValues(alpha: 0.35)),
                  ),
                  child: Center(
                    child: Text(
                      pet.initials,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium,
                      ),
                      Text(
                        pet.breed,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs + 2,
              runSpacing: AppSpacing.xs,
              children: [
                StatusPill(
                  label: pet.speciesLabel,
                  tone: StatusTone.neutral,
                  icon: Icons.pets_rounded,
                ),
                StatusPill(
                  label: '${pet.ageLabel} · ${pet.weightKg.toStringAsFixed(1)} kg',
                  tone: StatusTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            StatusPill(
              label: pet.nextDueLabel,
              tone: isCaughtUp ? StatusTone.success : StatusTone.accent,
              icon: isCaughtUp
                  ? Icons.check_circle_outline_rounded
                  : Icons.schedule_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashed-feel CTA card at the end of the pet carousel to add a new pet.
class AddPetCard extends StatelessWidget {
  const AddPetCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return SizedBox(
      width: 132,
      child: AppCard(
        variant: AppCardVariant.muted,
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.accentTint,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_rounded, color: colors.accent, size: 24),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Add Pet',
              style: context.textTheme.titleSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              'Dog or cat',
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal bottom sheet to add a new pet directly from the Home Dashboard.
Future<void> showAddPetSheet(
  BuildContext context, {
  required void Function({
    required String name,
    required PetSpecies species,
    required String breed,
    required String ageLabel,
    required double weightKg,
  }) onAdd,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetCtx) => _AddPetSheetContent(onAdd: onAdd),
  );
}

class _AddPetSheetContent extends StatefulWidget {
  const _AddPetSheetContent({required this.onAdd});

  final void Function({
    required String name,
    required PetSpecies species,
    required String breed,
    required String ageLabel,
    required double weightKg,
  }) onAdd;

  @override
  State<_AddPetSheetContent> createState() => _AddPetSheetContentState();
}

class _AddPetSheetContentState extends State<_AddPetSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _ageCtrl = TextEditingController(text: '2 yrs');
  final _weightCtrl = TextEditingController(text: '10.0');
  PetSpecies _species = PetSpecies.dog;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _breedCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xs,
        AppSpacing.xl,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add a Pet', style: context.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Keep breed and coat notes handy for faster booking.',
                style: context.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppSegmentedTabs(
                labels: const ['Dog', 'Cat'],
                selectedIndex: _species == PetSpecies.dog ? 0 : 1,
                onChanged: (i) => setState(
                  () => _species = i == 0 ? PetSpecies.dog : PetSpecies.cat,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Pet Name',
                hint: 'e.g., Coco',
                controller: _nameCtrl,
                prefixIcon: Icons.pets_rounded,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter your pet name'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Breed',
                hint: 'e.g., Shih Tzu',
                controller: _breedCtrl,
                prefixIcon: Icons.badge_outlined,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter breed' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Age',
                      hint: '2 yrs',
                      controller: _ageCtrl,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppTextField(
                      label: 'Weight (kg)',
                      hint: '10.0',
                      controller: _weightCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Valid kg';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Save Pet',
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  widget.onAdd(
                    name: _nameCtrl.text,
                    species: _species,
                    breed: _breedCtrl.text,
                    ageLabel: _ageCtrl.text,
                    weightKg: double.parse(_weightCtrl.text.trim()),
                  );
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
