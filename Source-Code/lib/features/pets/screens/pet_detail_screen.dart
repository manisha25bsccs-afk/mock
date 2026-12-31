import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_models.dart';
import '../../../models/pet.dart';
import '../../home/controllers/home_controller.dart';
import '../../photos/controllers/grooming_photos_controller.dart';
import '../../photos/widgets/before_after_slider.dart';
import '../widgets/pet_avatar.dart';

/// Detailed pet profile showing preferences, allergies, special instructions,
/// upcoming bookings, and complete grooming history.
class PetDetailScreen extends ConsumerWidget {
  const PetDetailScreen({super.key, required this.petId});

  final String petId;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text('Remove ${pet.name}?'),
        content: const Text(
          'This removes the pet profile from My Pets. Existing booking records stay intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          AppButton(
            label: 'Delete',
            variant: AppButtonVariant.destructive,
            size: AppButtonSize.small,
            onPressed: () => Navigator.of(dialogCtx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ref.read(homeControllerProvider.notifier).removePet(pet.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed ${pet.name}.')),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/pets');
      }
    }
  }

  Future<void> _openAddTagSheet(
    BuildContext context, {
    required String title,
    required String hint,
    required List<String> suggestions,
    required ValueChanged<String> onAdd,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddTagSheet(
        title: title,
        hint: hint,
        suggestions: suggestions,
        onAdd: onAdd,
      ),
    );
  }

  Future<void> _openInstructionsSheet(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EditInstructionsSheet(
        initialValue: pet.effectiveInstructions,
        petName: pet.name,
        onSave: (value) {
          ref
              .read(homeControllerProvider.notifier)
              .updateSpecialInstructions(pet.id, value);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Special instructions updated.')),
          );
        },
      ),
    );
  }

  Future<void> _openLogHistorySheet(
    BuildContext context,
    WidgetRef ref,
    Pet pet,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _LogHistorySheet(
        petName: pet.name,
        onSave: (entry) {
          ref
              .read(homeControllerProvider.notifier)
              .addGroomingHistoryEntry(pet.id, entry);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Logged visit for ${pet.name}.')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeControllerProvider);
    final pet = homeState.petById(petId);
    final colors = context.groomColors;

    if (pet == null) {
      return ResponsiveFrame(
        child: Scaffold(
          appBar: AppTopBar(
            title: 'Pet Profile',
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/pets'),
            ),
          ),
          body: EmptyStateView(
            icon: Icons.pets_rounded,
            title: 'Pet not found',
            message: 'This pet profile may have been removed.',
            actionLabel: 'Back to My Pets',
            onActionTap: () => context.go('/pets'),
          ),
        ),
      );
    }

    final petUpcoming = homeState.bookings
        .where(
          (b) =>
              b.status == BookingStatus.upcoming &&
              b.petName.toLowerCase() == pet.name.toLowerCase(),
        )
        .toList();
    final isCaughtUp = pet.nextDueLabel.toLowerCase().contains('caught up');
    final instructions = pet.effectiveInstructions;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: pet.name,
          subtitle: '${pet.speciesLabel} · ${pet.breed}',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/pets'),
          ),
          actions: [
            IconButton(
              tooltip: 'Edit ${pet.name}',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/pets/${pet.id}/edit'),
            ),
            IconButton(
              tooltip: 'Delete ${pet.name}',
              icon: Icon(Icons.delete_outline_rounded, color: colors.error),
              onPressed: () => _confirmDelete(context, ref, pet),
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
            // Hero Profile Banner
            AppAccentCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Row(
                children: [
                  PetAvatar.fromPet(pet, size: 78, isCircular: true),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet.name,
                          style: context.textTheme.headlineMedium?.copyWith(
                            color: AppColors.cream,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${pet.breed} · ${pet.genderLabel}',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: AppColors.cream.withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm + 2),
                        StatusPill(
                          label: pet.nextDueLabel,
                          tone: isCaughtUp
                              ? StatusTone.success
                              : StatusTone.accent,
                          icon: isCaughtUp
                              ? Icons.check_circle_outline_rounded
                              : Icons.schedule_rounded,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Quick Metrics Strip
            Row(
              children: [
                Expanded(
                  child: _MetricTile(label: 'Age', value: pet.ageLabel),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MetricTile(
                    label: 'Weight',
                    value: '${pet.weightKg.toStringAsFixed(1)} kg',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MetricTile(
                    label: 'Visits',
                    value: '${pet.groomingHistory.length}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MetricTile(
                    label: 'Allergies',
                    value: '${pet.allergies.length}',
                    highlightError: pet.allergies.isNotEmpty,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Grooming Preferences
            SectionHeader(
              title: 'Grooming Preferences',
              subtitle: 'Saved styles, shampoos & comfort settings',
              actionLabel: '+ Add',
              onActionTap: () => _openAddTagSheet(
                context,
                title: 'Add Grooming Preference',
                hint: 'e.g., Hypoallergenic shampoo',
                suggestions: const [
                  'Low-noise dryer',
                  'Teddy bear cut',
                  'Oatmeal bath',
                  'Sanitary trim',
                  'Nail buffing',
                ],
                onAdd: (tag) => ref
                    .read(homeControllerProvider.notifier)
                    .addGroomingPreference(pet.id, tag),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: pet.groomingPreferences.isEmpty
                  ? Text(
                      'No grooming preferences recorded yet. Tap "+ Add" to save coat and bath preferences.',
                      style: context.textTheme.bodySmall,
                    )
                  : Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final pref in pet.groomingPreferences)
                          InputChip(
                            label: Text(pref),
                            backgroundColor: colors.accentTint,
                            side: BorderSide(
                              color: colors.accent.withValues(alpha: 0.35),
                            ),
                            labelStyle: context.textTheme.labelMedium?.copyWith(
                              color: context.colorScheme.onSurface,
                            ),
                            deleteIconColor: colors.textSecondary,
                            onDeleted: () => ref
                                .read(homeControllerProvider.notifier)
                                .removeGroomingPreference(pet.id, pref),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Allergies & Sensitivities
            SectionHeader(
              title: 'Allergies & Sensitivities',
              subtitle: 'Flagged automatically for every groomer',
              actionLabel: '+ Add',
              onActionTap: () => _openAddTagSheet(
                context,
                title: 'Add Allergy or Sensitivity',
                hint: 'e.g., Tea tree oil',
                suggestions: const [
                  'Fragranced shampoo',
                  'Sulfates',
                  'Citrus scents',
                  'Sensitive ears',
                  'Chicken treats',
                ],
                onAdd: (tag) => ref
                    .read(homeControllerProvider.notifier)
                    .addAllergy(pet.id, tag),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: pet.allergies.isEmpty
                  ? const StatusPill(
                      label: 'No known allergies recorded',
                      tone: StatusTone.success,
                      icon: Icons.verified_user_outlined,
                    )
                  : Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final allergy in pet.allergies)
                          InputChip(
                            avatar: Icon(
                              Icons.warning_amber_rounded,
                              size: 16,
                              color: colors.error,
                            ),
                            label: Text(allergy),
                            backgroundColor: colors.errorTint,
                            side: BorderSide(
                              color: colors.error.withValues(alpha: 0.35),
                            ),
                            labelStyle: context.textTheme.labelMedium?.copyWith(
                              color: colors.error,
                              fontWeight: FontWeight.w600,
                            ),
                            deleteIconColor: colors.error,
                            onDeleted: () => ref
                                .read(homeControllerProvider.notifier)
                                .removeAllergy(pet.id, allergy),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Special Instructions
            SectionHeader(
              title: 'Special Instructions',
              subtitle: 'Behavior, handling & care reminders',
              actionLabel: 'Edit',
              onActionTap: () => _openInstructionsSheet(context, ref, pet),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              variant: AppCardVariant.muted,
              onTap: () => _openInstructionsSheet(context, ref, pet),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: AppIconSizes.md,
                    color: colors.accent,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      instructions.isEmpty
                          ? 'Tap to add special handling instructions for your groomer.'
                          : instructions,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: instructions.isEmpty
                            ? colors.textMuted
                            : context.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Upcoming Appointments for this Pet
            if (petUpcoming.isNotEmpty) ...[
              SectionHeader(
                title: 'Upcoming Visits',
                subtitle: '${petUpcoming.length} scheduled for ${pet.name}',
              ),
              const SizedBox(height: AppSpacing.md),
              for (final booking in petUpcoming) ...[
                AppCard(
                  onTap: () => context.go('/bookings'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.serviceName,
                              style: context.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${booking.dateLabel} · ${booking.timeSlot} · ${booking.studioName}',
                              style: context.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const StatusPill(
                        label: 'UPCOMING',
                        tone: StatusTone.info,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.xl),
            ],

            // Grooming History
            SectionHeader(
              title: 'Before & After Photos',
              subtitle: 'Linked transformations for ${pet.name}',
              actionLabel: '+ Upload',
              onActionTap: () =>
                  context.push('/photos/upload?petId=${pet.id}'),
            ),
            const SizedBox(height: AppSpacing.md),
            Builder(
              builder: (context) {
                final petPhotos = ref
                    .watch(groomingPhotosProvider)
                    .where((p) => p.petId == pet.id)
                    .toList();
                if (petPhotos.isEmpty) {
                  return AppCard(
                    variant: AppCardVariant.muted,
                    child: Row(
                      children: [
                        Icon(Icons.photo_library_outlined,
                            color: colors.accent),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'No before & after photos uploaded for ${pet.name} yet.',
                            style: context.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    for (var i = 0; i < petPhotos.length; i++) ...[
                      PhotoSetCard(
                        photoSet: petPhotos[i],
                        onTap: () => context.push('/photos/${petPhotos[i].id}'),
                      ),
                      if (i < petPhotos.length - 1)
                        const SizedBox(height: AppSpacing.md),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xxl),

            SectionHeader(
              title: 'Grooming History',
              subtitle: '${pet.groomingHistory.length} past sessions',
              actionLabel: '+ Log Visit',
              onActionTap: () => _openLogHistorySheet(context, ref, pet),
            ),
            const SizedBox(height: AppSpacing.md),
            if (pet.groomingHistory.isEmpty)
              AppCard(
                variant: AppCardVariant.muted,
                padding: EdgeInsets.zero,
                child: EmptyStateView(
                  icon: Icons.history_rounded,
                  title: 'No grooming history yet',
                  message:
                      'Log past sessions or complete a booking to build ${pet.name}’s timeline.',
                  actionLabel: 'Log Visit',
                  onActionTap: () => _openLogHistorySheet(context, ref, pet),
                ),
              )
            else
              for (var i = 0; i < pet.groomingHistory.length; i++) ...[
                _HistoryTimelineCard(entry: pet.groomingHistory[i]),
                if (i < pet.groomingHistory.length - 1)
                  const SizedBox(height: AppSpacing.md),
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
            child: AppButton(
              label: 'Book Groom for ${pet.name}',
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

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    this.highlightError = false,
  });

  final String label;
  final String value;
  final bool highlightError;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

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
            style: context.textTheme.titleSmall?.copyWith(
              color: highlightError
                  ? colors.error
                  : context.colorScheme.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTimelineCard extends StatelessWidget {
  const _HistoryTimelineCard({required this.entry});

  final GroomingHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(
                label: entry.dateLabel,
                tone: StatusTone.neutral,
                icon: Icons.calendar_today_outlined,
              ),
              const SizedBox(width: AppSpacing.sm),
              RatingBadge(rating: entry.rating),
              const Spacer(),
              Text(
                '${AppConstants.currencySymbol}${entry.price.toInt()}',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(entry.serviceName, style: context.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            '${entry.studioName} · Stylist: ${entry.stylistName}',
            style: context.textTheme.bodySmall,
          ),
          if (entry.notes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm + 2),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: AppRadii.button,
              ),
              child: Text(
                entry.notes,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AddTagSheet extends StatefulWidget {
  const _AddTagSheet({
    required this.title,
    required this.hint,
    required this.suggestions,
    required this.onAdd,
  });

  final String title;
  final String hint;
  final List<String> suggestions;
  final ValueChanged<String> onAdd;

  @override
  State<_AddTagSheet> createState() => _AddTagSheetState();
}

class _AddTagSheetState extends State<_AddTagSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit(String value) {
    final clean = value.trim();
    if (clean.isEmpty) return;
    widget.onAdd(clean);
    Navigator.of(context).pop();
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: context.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              hint: widget.hint,
              controller: _ctrl,
              prefixIcon: Icons.add_circle_outline_rounded,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final item in widget.suggestions)
                  ActionChip(
                    label: Text(item),
                    onPressed: () => _submit(item),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Save',
              isFullWidth: true,
              onPressed: () => _submit(_ctrl.text),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditInstructionsSheet extends StatefulWidget {
  const _EditInstructionsSheet({
    required this.initialValue,
    required this.petName,
    required this.onSave,
  });

  final String initialValue;
  final String petName;
  final ValueChanged<String> onSave;

  @override
  State<_EditInstructionsSheet> createState() => _EditInstructionsSheetState();
}

class _EditInstructionsSheetState extends State<_EditInstructionsSheet> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _ctrl.dispose();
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Instructions for ${widget.petName}',
              style: context.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Shared with your assigned groomer before every visit.',
              style: context.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              hint: 'Dryer sensitivity, treat breaks, handling notes...',
              controller: _ctrl,
              maxLines: 4,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Save Instructions',
              isFullWidth: true,
              onPressed: () {
                widget.onSave(_ctrl.text);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LogHistorySheet extends StatefulWidget {
  const _LogHistorySheet({
    required this.petName,
    required this.onSave,
  });

  final String petName;
  final ValueChanged<GroomingHistoryEntry> onSave;

  @override
  State<_LogHistorySheet> createState() => _LogHistorySheetState();
}

class _LogHistorySheetState extends State<_LogHistorySheet> {
  final _formKey = GlobalKey<FormState>();
  final _serviceCtrl = TextEditingController();
  final _studioCtrl = TextEditingController(text: 'PawSpa Atelier · Indiranagar');
  final _stylistCtrl = TextEditingController(text: 'Rhea Nair');
  final _priceCtrl = TextEditingController(text: '999');
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _serviceCtrl.dispose();
    _studioCtrl.dispose();
    _stylistCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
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
              Text(
                'Log Grooming Visit',
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Record a completed session for ${widget.petName}.',
                style: context.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Service',
                hint: 'e.g., Full Groom & De-shed',
                controller: _serviceCtrl,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter service name'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Studio',
                controller: _studioCtrl,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Stylist',
                      controller: _stylistCtrl,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppTextField(
                      label: 'Price (${AppConstants.currencySymbol})',
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          double.tryParse(v?.trim() ?? '') == null
                              ? 'Valid price'
                              : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Visit Notes (Optional)',
                hint: 'Coat condition, trim length, behavior...',
                controller: _notesCtrl,
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Add to History',
                isFullWidth: true,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  widget.onSave(
                    GroomingHistoryEntry(
                      id: 'gh-${DateTime.now().microsecondsSinceEpoch}',
                      dateLabel: 'Dec 31, 2026',
                      serviceName: _serviceCtrl.text.trim(),
                      studioName: _studioCtrl.text.trim(),
                      stylistName: _stylistCtrl.text.trim(),
                      price: double.parse(_priceCtrl.text.trim()),
                      rating: 5.0,
                      notes: _notesCtrl.text.trim(),
                    ),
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
