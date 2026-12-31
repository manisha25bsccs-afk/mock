import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/pet.dart';
import '../../home/controllers/home_controller.dart';
import '../../pets/widgets/pet_avatar.dart';
import '../../photos/widgets/before_after_slider.dart';
import '../providers/grooming_history_provider.dart';

/// Complete Grooming History view aggregating dates, packages, pet details,
/// session notes, and linked before-and-after photos across all pets.
class GroomingHistoryScreen extends ConsumerStatefulWidget {
  const GroomingHistoryScreen({super.key, this.initialPetId});

  final String? initialPetId;

  @override
  ConsumerState<GroomingHistoryScreen> createState() =>
      _GroomingHistoryScreenState();
}

class _GroomingHistoryScreenState extends ConsumerState<GroomingHistoryScreen> {
  String _searchQuery = '';
  String? _selectedPetId;
  bool _photosOnly = false;

  @override
  void initState() {
    super.initState();
    _selectedPetId = widget.initialPetId;
  }

  Future<void> _openLogVisitSheet(List<Pet> pets) {
    if (pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a pet first to log a visit.')),
      );
      return Future.value();
    }
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _LogVisitSheet(
        pets: pets,
        initialPetId: _selectedPetId ?? pets.first.id,
        onSave: (petId, entry) {
          ref
              .read(homeControllerProvider.notifier)
              .addGroomingHistoryEntry(petId, entry);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Visit added to Grooming History.')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allRecords = ref.watch(groomingHistoryProvider);
    final pets = ref.watch(homeControllerProvider).pets;
    final query = _searchQuery.trim().toLowerCase();

    final filtered = allRecords.where((rec) {
      if (_selectedPetId != null && rec.pet.id != _selectedPetId) return false;
      if (_photosOnly && !rec.hasPhotos) return false;
      if (query.isEmpty) return true;
      return rec.packageName.toLowerCase().contains(query) ||
          rec.pet.name.toLowerCase().contains(query) ||
          rec.pet.breed.toLowerCase().contains(query) ||
          rec.studioName.toLowerCase().contains(query) ||
          rec.stylistName.toLowerCase().contains(query) ||
          rec.notes.toLowerCase().contains(query) ||
          rec.dateLabel.toLowerCase().contains(query);
    }).toList();

    final totalSpent =
        filtered.fold<double>(0, (sum, item) => sum + item.price);
    final photoCount = filtered.where((r) => r.hasPhotos).length;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Grooming History',
          subtitle: '${filtered.length} recorded visits',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/bookings'),
          ),
          actions: [
            IconButton(
              tooltip: 'Log visit',
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _openLogVisitSheet(pets),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Summary metrics row
                  Row(
                    children: [
                      Expanded(
                        child: _HistoryStatTile(
                          value: '${filtered.length}',
                          label: 'Visits',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _HistoryStatTile(
                          value:
                              '${AppConstants.currencySymbol}${totalSpent.toInt()}',
                          label: 'Total Spent',
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _HistoryStatTile(
                          value: '$photoCount',
                          label: 'With Photos',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  AppSearchBar(
                    hint: 'Search pet, package, date, notes...',
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: ChoiceChip(
                            label: Text('All (${allRecords.length})'),
                            selected: _selectedPetId == null && !_photosOnly,
                            onSelected: (_) => setState(() {
                              _selectedPetId = null;
                              _photosOnly = false;
                            }),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: FilterChip(
                            label: const Text('With Photos'),
                            selected: _photosOnly,
                            onSelected: (v) => setState(() => _photosOnly = v),
                          ),
                        ),
                        for (final pet in pets)
                          Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.sm),
                            child: ChoiceChip(
                              label: Text(pet.name),
                              selected: _selectedPetId == pet.id,
                              onSelected: (_) => setState(
                                () => _selectedPetId =
                                    _selectedPetId == pet.id ? null : pet.id,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.history_rounded,
                      title: 'No matching grooming history',
                      message:
                          'Try clearing filters or log a completed grooming session.',
                      actionLabel: 'Log Visit',
                      onActionTap: () => _openLogVisitSheet(pets),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.pagePadding),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) => _HistoryRecordCard(
                        record: filtered[index],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryStatTile extends StatelessWidget {
  const _HistoryStatTile({required this.value, required this.label});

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

class _HistoryRecordCard extends StatelessWidget {
  const _HistoryRecordCard({required this.record});

  final GroomingHistoryRecord record;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    final photoSet = record.photoSet;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date, Rating & Price Header
          Row(
            children: [
              StatusPill(
                label: record.dateLabel,
                tone: StatusTone.neutral,
                icon: Icons.calendar_today_outlined,
              ),
              const SizedBox(width: AppSpacing.sm),
              RatingBadge(rating: record.rating),
              const Spacer(),
              Text(
                '${AppConstants.currencySymbol}${record.price.toInt()}',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Package & Studio
          Wrap(
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(record.packageName, style: context.textTheme.titleMedium),
              if (record.bookingCode != null)
                StatusPill(label: record.bookingCode!, tone: StatusTone.info),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${record.studioName} · Stylist: ${record.stylistName}',
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),

          // Pet Details Row
          InkWell(
            borderRadius: AppRadii.button,
            onTap: () => context.push('/pets/${record.pet.id}'),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: AppRadii.button,
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  PetAvatar.fromPet(record.pet, size: 42, isCircular: true),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.pet.name,
                          style: context.textTheme.titleSmall,
                        ),
                        Text(
                          '${record.pet.speciesLabel} · ${record.pet.breed} · ${record.pet.ageLabel} · ${record.pet.weightKg.toStringAsFixed(1)} kg',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: colors.textMuted,
                  ),
                ],
              ),
            ),
          ),

          // Notes
          if (record.notes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.sticky_note_2_outlined,
                  size: 16,
                  color: colors.accent,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    record.notes,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Before & After Photo Preview
          if (photoSet != null) ...[
            const SizedBox(height: AppSpacing.md),
            GestureDetector(
              onTap: () => context.push('/photos/${photoSet.id}'),
              child: SideBySideComparison(photoSet: photoSet, height: 132),
            ),
          ],

          const SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: colors.border),
          const SizedBox(height: AppSpacing.sm + 2),

          // Actions Row
          Row(
            children: [
              if (photoSet != null)
                Expanded(
                  child: AppButton(
                    label: 'Compare Photos',
                    variant: AppButtonVariant.outlined,
                    size: AppButtonSize.small,
                    leadingIcon: Icons.compare_rounded,
                    onPressed: () => context.push('/photos/${photoSet.id}'),
                  ),
                )
              else
                Expanded(
                  child: AppButton(
                    label: 'Add Photos',
                    variant: AppButtonVariant.outlined,
                    size: AppButtonSize.small,
                    leadingIcon: Icons.add_a_photo_outlined,
                    onPressed: () => context.push(
                      record.bookingId != null
                          ? '/photos/upload?petId=${record.pet.id}&bookingId=${record.bookingId}'
                          : '/photos/upload?petId=${record.pet.id}',
                    ),
                  ),
                ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Rebook',
                  size: AppButtonSize.small,
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => context.go('/schedule'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogVisitSheet extends StatefulWidget {
  const _LogVisitSheet({
    required this.pets,
    required this.initialPetId,
    required this.onSave,
  });

  final List<Pet> pets;
  final String initialPetId;
  final void Function(String petId, GroomingHistoryEntry entry) onSave;

  @override
  State<_LogVisitSheet> createState() => _LogVisitSheetState();
}

class _LogVisitSheetState extends State<_LogVisitSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _petId;
  final _packageCtrl = TextEditingController(text: 'Basic Bath');
  final _dateCtrl = TextEditingController(text: 'Dec 31, 2026');
  final _studioCtrl =
      TextEditingController(text: 'PawSpa Atelier · Indiranagar');
  final _stylistCtrl = TextEditingController(text: 'Rhea Nair');
  final _priceCtrl = TextEditingController(text: '599');
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _petId = widget.initialPetId;
  }

  @override
  void dispose() {
    _packageCtrl.dispose();
    _dateCtrl.dispose();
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
              Text('Log Grooming Visit', style: context.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _petId,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.pets_rounded, size: 19),
                ),
                items: [
                  for (final pet in widget.pets)
                    DropdownMenuItem(
                      value: pet.id,
                      child: Text('${pet.name} (${pet.breed})'),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _petId = v);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Package / Service',
                controller: _packageCtrl,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Date',
                      controller: _dateCtrl,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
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
              AppTextField(label: 'Studio', controller: _studioCtrl),
              const SizedBox(height: AppSpacing.md),
              AppTextField(label: 'Stylist', controller: _stylistCtrl),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Notes (Optional)',
                hint: 'Coat finish, behavior, shampoo used...',
                controller: _notesCtrl,
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Save Visit',
                isFullWidth: true,
                onPressed: () {
                  if (!(_formKey.currentState?.validate() ?? false)) return;
                  widget.onSave(
                    _petId,
                    GroomingHistoryEntry(
                      id: 'gh-${DateTime.now().microsecondsSinceEpoch}',
                      dateLabel: _dateCtrl.text.trim(),
                      serviceName: _packageCtrl.text.trim(),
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
