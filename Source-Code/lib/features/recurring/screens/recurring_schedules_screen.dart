import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/breed_recommendations_data.dart';
import '../../../models/grooming_package.dart';
import '../../../models/pet.dart';
import '../../../models/recurring_schedule.dart';
import '../../home/controllers/home_controller.dart';
import '../../notifications/controllers/notifications_controller.dart';
import '../../packages/controllers/packages_controller.dart';
import '../../pets/widgets/pet_avatar.dart';
import '../controllers/recurring_schedules_controller.dart';

/// Recurring grooming plans, breed-based recommendations, preferred dates,
/// frequency controls, and next appointment reminders.
class RecurringSchedulesScreen extends ConsumerWidget {
  const RecurringSchedulesScreen({super.key, this.initialPetId});

  final String? initialPetId;

  Future<void> _openEditorSheet(
    BuildContext context,
    WidgetRef ref, {
    RecurringSchedule? existing,
    Pet? preselectedPet,
    BreedRecommendation? fromRecommendation,
  }) {
    final pets = ref.read(homeControllerProvider).pets;
    final packages = ref.read(packagesControllerProvider).packages;
    if (pets.isEmpty || packages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a pet first to create a schedule.')),
      );
      return Future.value();
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RecurringScheduleSheet(
        pets: pets,
        packages: packages,
        existing: existing,
        preselectedPet: preselectedPet,
        recommendation: fromRecommendation,
        onSave: (draft) {
          final notifier = ref.read(recurringSchedulesProvider.notifier);
          if (existing != null) {
            final updated = existing.copyWith(
              petId: draft.petId,
              petName: draft.petName,
              packageId: draft.packageId,
              packageName: draft.packageName,
              frequency: draft.frequency,
              preferredDay: draft.preferredDay,
              preferredTimeSlot: draft.preferredTimeSlot,
              nextAppointmentDate: draft.nextAppointmentDate,
              reminderEnabled: draft.reminderEnabled,
              reminderDaysBefore: draft.reminderDaysBefore,
            );
            notifier.updateSchedule(updated);
            ref
                .read(notificationsProvider.notifier)
                .syncRecurringReminder(updated);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Updated plan for ${draft.petName}.')),
            );
          } else {
            final created = notifier.addSchedule(
              petId: draft.petId,
              petName: draft.petName,
              packageId: draft.packageId,
              packageName: draft.packageName,
              frequency: draft.frequency,
              preferredDay: draft.preferredDay,
              preferredTimeSlot: draft.preferredTimeSlot,
              nextAppointmentDate: draft.nextAppointmentDate,
              reminderEnabled: draft.reminderEnabled,
              reminderDaysBefore: draft.reminderDaysBefore,
            );
            ref
                .read(notificationsProvider.notifier)
                .syncRecurringReminder(created);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Recurring plan saved for ${draft.petName}!'),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedules = ref.watch(recurringSchedulesProvider);
    final controller = ref.read(recurringSchedulesProvider.notifier);
    final pets = ref.watch(homeControllerProvider).pets;
    final colors = context.groomColors;

    final visibleSchedules = initialPetId == null
        ? schedules
        : schedules.where((s) => s.petId == initialPetId).toList();

    final upcomingActive = visibleSchedules
        .where((s) => s.isActive && s.reminderEnabled)
        .toList()
      ..sort((a, b) => a.nextAppointmentDate.compareTo(b.nextAppointmentDate));
    final nextReminder =
        upcomingActive.isEmpty ? null : upcomingActive.first;

    final recommendationsPets = initialPetId == null
        ? pets
        : pets.where((p) => p.id == initialPetId).toList();

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Recurring Schedules',
          subtitle: '${visibleSchedules.where((s) => s.isActive).length} active plans',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
          ),
          actions: [
            IconButton(
              tooltip: 'New recurring schedule',
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _openEditorSheet(context, ref),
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
            // Next Appointment Reminder Hero Banner
            if (nextReminder != null) ...[
              AppAccentCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const StatusPill(
                          label: 'NEXT REMINDER',
                          tone: StatusTone.accent,
                          icon: Icons.notifications_active_outlined,
                        ),
                        const Spacer(),
                        StatusPill(
                          label: nextReminder.countdownLabel,
                          tone: nextReminder.daysUntilNext <= 3
                              ? StatusTone.warning
                              : StatusTone.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '${nextReminder.petName} · ${nextReminder.packageName}',
                      style: context.textTheme.headlineSmall?.copyWith(
                        color: AppColors.cream,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${nextReminder.formattedNextDate} at ${nextReminder.preferredTimeSlot} · ${nextReminder.frequency.label}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.cream.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      nextReminder.reminderSummary,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: AppColors.brassLight,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Book This Slot',
                            variant: AppButtonVariant.brass,
                            size: AppButtonSize.small,
                            onPressed: () => context.go(
                              '/schedule?packageId=${nextReminder.packageId}',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            label: 'Complete & Next',
                            variant: AppButtonVariant.secondary,
                            size: AppButtonSize.small,
                            onPressed: () {
                              controller.markDoneAndAdvance(nextReminder.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Scheduled next ${nextReminder.frequency.label.toLowerCase()} reminder for ${nextReminder.petName}.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],

            // Breed-Based Recommendations
            if (recommendationsPets.isNotEmpty) ...[
              const SectionHeader(
                title: 'Breed Recommendations',
                subtitle: 'Tailored cadence & package for each pet’s coat',
              ),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final pet in recommendationsPets) ...[
                      Builder(
                        builder: (context) {
                          final rec = BreedRecommendationsData.forPet(pet);
                          return _RecommendationCard(
                            pet: pet,
                            recommendation: rec,
                            onApply: () => _openEditorSheet(
                              context,
                              ref,
                              preselectedPet: pet,
                              fromRecommendation: rec,
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: AppSpacing.md),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],

            // Saved Recurring Schedules
            SectionHeader(
              title: 'Saved Schedules',
              subtitle: 'Manage frequency, preferred dates & reminders',
              actionLabel: '+ New',
              onActionTap: () => _openEditorSheet(context, ref),
            ),
            const SizedBox(height: AppSpacing.md),
            if (visibleSchedules.isEmpty)
              AppCard(
                variant: AppCardVariant.muted,
                padding: EdgeInsets.zero,
                child: EmptyStateView(
                  icon: Icons.event_repeat_rounded,
                  title: 'No recurring plans yet',
                  message:
                      'Apply a breed recommendation above or create a custom schedule.',
                  actionLabel: 'Create Schedule',
                  onActionTap: () => _openEditorSheet(context, ref),
                ),
              )
            else
              for (var i = 0; i < visibleSchedules.length; i++) ...[
                _ScheduleCard(
                  schedule: visibleSchedules[i],
                  onEdit: () => _openEditorSheet(
                    context,
                    ref,
                    existing: visibleSchedules[i],
                  ),
                  onToggleActive: () =>
                      controller.toggleActive(visibleSchedules[i].id),
                  onToggleReminder: () =>
                      controller.toggleReminder(visibleSchedules[i].id),
                  onAdvance: () {
                    controller.markDoneAndAdvance(visibleSchedules[i].id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Advanced ${visibleSchedules[i].petName}’s next appointment date.',
                        ),
                      ),
                    );
                  },
                  onDelete: () {
                    controller.removeSchedule(visibleSchedules[i].id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Removed schedule for ${visibleSchedules[i].petName}.',
                        ),
                      ),
                    );
                  },
                  onBookNow: () => context.go(
                    '/schedule?packageId=${visibleSchedules[i].packageId}',
                  ),
                ),
                if (i < visibleSchedules.length - 1)
                  const SizedBox(height: AppSpacing.md),
              ],
            const SizedBox(height: AppSpacing.md),
            Text(
              'Reminders are displayed in-app as scheduled local notifications in this MVP.',
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openEditorSheet(context, ref),
          icon: const Icon(Icons.event_repeat_rounded),
          label: const Text('New Plan'),
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    required this.pet,
    required this.recommendation,
    required this.onApply,
  });

  final Pet pet;
  final BreedRecommendation recommendation;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return SizedBox(
      width: 264,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PetAvatar.fromPet(pet, size: 42, isCircular: true),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pet.name, style: context.textTheme.titleSmall),
                      Text(
                        '${pet.breed} · ${recommendation.coatType}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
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
                  label: recommendation.recommendedPackageName,
                  tone: StatusTone.accent,
                ),
                StatusPill(
                  label: recommendation.recommendedFrequency.label,
                  tone: StatusTone.info,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              recommendation.rationale,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Apply Plan',
              variant: AppButtonVariant.outlined,
              size: AppButtonSize.small,
              isFullWidth: true,
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: onApply,
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.schedule,
    required this.onEdit,
    required this.onToggleActive,
    required this.onToggleReminder,
    required this.onAdvance,
    required this.onDelete,
    required this.onBookNow,
  });

  final RecurringSchedule schedule;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onToggleReminder;
  final VoidCallback onAdvance;
  final VoidCallback onDelete;
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return AppCard(
      variant: schedule.isActive
          ? AppCardVariant.elevated
          : AppCardVariant.muted,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusPill(
                label: schedule.isActive ? 'ACTIVE' : 'PAUSED',
                tone: schedule.isActive
                    ? StatusTone.success
                    : StatusTone.neutral,
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              StatusPill(
                label: schedule.frequency.label,
                tone: StatusTone.info,
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Edit schedule',
                icon: const Icon(Icons.edit_outlined, size: 19),
                onPressed: onEdit,
              ),
              IconButton(
                tooltip: 'Delete schedule',
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: colors.error,
                ),
                onPressed: onDelete,
              ),
            ],
          ),
          Text(
            '${schedule.petName} · ${schedule.packageName}',
            style: context.textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            'Preferred: ${schedule.preferredDay}s at ${schedule.preferredTimeSlot}',
            style: context.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: AppRadii.button,
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: colors.accent,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Next: ${schedule.formattedNextDate}',
                        style: context.textTheme.titleSmall,
                      ),
                      Text(
                        schedule.reminderSummary,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  label: schedule.countdownLabel,
                  tone: schedule.daysUntilNext <= 3
                      ? StatusTone.warning
                      : StatusTone.accent,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                schedule.reminderEnabled
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                size: 18,
                color: schedule.reminderEnabled
                    ? colors.accent
                    : colors.textMuted,
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Text('Reminder', style: context.textTheme.labelMedium),
              Switch(
                value: schedule.reminderEnabled,
                onChanged: (_) => onToggleReminder(),
              ),
              const Spacer(),
              TextButton(
                onPressed: onToggleActive,
                child: Text(schedule.isActive ? 'Pause' : 'Resume'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Next Cycle',
                  variant: AppButtonVariant.outlined,
                  size: AppButtonSize.small,
                  leadingIcon: Icons.skip_next_rounded,
                  onPressed: onAdvance,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Book Now',
                  size: AppButtonSize.small,
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: onBookNow,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecurringScheduleSheet extends StatefulWidget {
  const _RecurringScheduleSheet({
    required this.pets,
    required this.packages,
    required this.onSave,
    this.existing,
    this.preselectedPet,
    this.recommendation,
  });

  final List<Pet> pets;
  final List<GroomingPackage> packages;
  final RecurringSchedule? existing;
  final Pet? preselectedPet;
  final BreedRecommendation? recommendation;
  final ValueChanged<RecurringSchedule> onSave;

  @override
  State<_RecurringScheduleSheet> createState() =>
      _RecurringScheduleSheetState();
}

class _RecurringScheduleSheetState extends State<_RecurringScheduleSheet> {
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _slots = ['09:30 AM', '10:30 AM', '12:00 PM', '04:00 PM'];

  late String _petId;
  late String _packageId;
  late GroomingFrequency _frequency;
  late String _preferredDay;
  late String _preferredSlot;
  late DateTime _nextDate;
  late bool _reminderEnabled;
  late int _reminderDaysBefore;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final rec = widget.recommendation;
    final today = DateTime.now();

    _petId = e?.petId ?? widget.preselectedPet?.id ?? widget.pets.first.id;
    _packageId = e?.packageId ??
        rec?.recommendedPackageId ??
        widget.packages.first.id;
    _frequency =
        e?.frequency ?? rec?.recommendedFrequency ?? GroomingFrequency.every4Weeks;
    _preferredDay = e?.preferredDay ?? 'Saturday';
    _preferredSlot = e?.preferredTimeSlot ?? '10:30 AM';
    _nextDate = e?.nextAppointmentDate ??
        DateTime(today.year, today.month, today.day)
            .add(Duration(days: _frequency.intervalDays));
    _reminderEnabled = e?.reminderEnabled ?? true;
    _reminderDaysBefore = e?.reminderDaysBefore ?? 2;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextDate.isBefore(now) ? now : _nextDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _nextDate = picked;
        _preferredDay = DateFormat('EEEE').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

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
              widget.existing == null
                  ? 'Create Recurring Schedule'
                  : 'Edit Recurring Schedule',
              style: context.textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),

            Text('Pet', style: context.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: widget.pets.any((p) => p.id == _petId)
                  ? _petId
                  : widget.pets.first.id,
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

            Text('Package', style: context.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: widget.packages.any((p) => p.id == _packageId)
                  ? _packageId
                  : widget.packages.first.id,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.content_cut_rounded, size: 19),
              ),
              items: [
                for (final pkg in widget.packages)
                  DropdownMenuItem(value: pkg.id, child: Text(pkg.name)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _packageId = v);
              },
            ),
            const SizedBox(height: AppSpacing.md),

            Text('Frequency', style: context.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs + 2,
              runSpacing: AppSpacing.xs,
              children: [
                for (final freq in GroomingFrequency.values)
                  ChoiceChip(
                    label: Text(freq.label),
                    selected: _frequency == freq,
                    onSelected: (_) => setState(() => _frequency = freq),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            Text('Preferred Next Date', style: context.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              variant: AppCardVariant.muted,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 2,
              ),
              onTap: _pickDate,
              child: Row(
                children: [
                  Icon(Icons.calendar_month_rounded,
                      size: 18, color: colors.accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      DateFormat('EEE, MMM d, y').format(_nextDate),
                      style: context.textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    'Change',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: colors.accent,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            Text('Preferred Day & Time', style: context.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _weekdays.contains(_preferredDay)
                  ? _preferredDay
                  : 'Saturday',
              items: [
                for (final day in _weekdays)
                  DropdownMenuItem(value: day, child: Text('${day}s')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _preferredDay = v);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final slot in _slots)
                  ChoiceChip(
                    label: Text(slot),
                    selected: _preferredSlot == slot,
                    onSelected: (_) => setState(() => _preferredSlot = slot),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Next appointment reminder'),
              subtitle: const Text('Show countdown & pre-visit alert'),
              value: _reminderEnabled,
              onChanged: (v) => setState(() => _reminderEnabled = v),
            ),
            if (_reminderEnabled) ...[
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final days in [1, 2, 3])
                    ChoiceChip(
                      label: Text('$days ${days == 1 ? 'day' : 'days'} before'),
                      selected: _reminderDaysBefore == days,
                      onSelected: (_) =>
                          setState(() => _reminderDaysBefore = days),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.xl),

            AppButton(
              label: widget.existing == null ? 'Save Plan' : 'Update Plan',
              isFullWidth: true,
              size: AppButtonSize.large,
              onPressed: () {
                final pet = widget.pets.firstWhere((p) => p.id == _petId);
                final pkg =
                    widget.packages.firstWhere((p) => p.id == _packageId);
                widget.onSave(
                  RecurringSchedule(
                    id: widget.existing?.id ?? '',
                    petId: pet.id,
                    petName: pet.name,
                    packageId: pkg.id,
                    packageName: pkg.name,
                    frequency: _frequency,
                    preferredDay: _preferredDay,
                    preferredTimeSlot: _preferredSlot,
                    nextAppointmentDate: _nextDate,
                    reminderEnabled: _reminderEnabled,
                    reminderDaysBefore: _reminderDaysBefore,
                  ),
                );
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
