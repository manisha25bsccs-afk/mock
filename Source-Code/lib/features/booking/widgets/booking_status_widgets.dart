import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_models.dart';

/// Consistent status badge for upcoming, completed, and cancelled bookings.
class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      BookingStatus.upcoming => const StatusPill(
          label: 'UPCOMING',
          tone: StatusTone.info,
          icon: Icons.event_available_rounded,
        ),
      BookingStatus.completed => const StatusPill(
          label: 'COMPLETED',
          tone: StatusTone.success,
          icon: Icons.check_circle_outline_rounded,
        ),
      BookingStatus.cancelled => const StatusPill(
          label: 'CANCELLED',
          tone: StatusTone.error,
          icon: Icons.cancel_outlined,
        ),
    };
  }
}

/// Visual status progression timeline for a booking.
class BookingTimeline extends StatelessWidget {
  const BookingTimeline({super.key, required this.booking});

  final PetBooking booking;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    final steps = switch (booking.status) {
      BookingStatus.upcoming => [
          _TimelineStep(
            title: 'Booking Placed',
            subtitle: booking.createdAtLabel,
            done: true,
            color: colors.success,
          ),
          _TimelineStep(
            title: 'Slot Confirmed',
            subtitle: '${booking.dateLabel} · ${booking.timeSlot}',
            done: true,
            color: colors.info,
          ),
          _TimelineStep(
            title: 'Grooming Session',
            subtitle: booking.serviceMode,
            done: false,
            color: colors.textMuted,
          ),
        ],
      BookingStatus.completed => [
          _TimelineStep(
            title: 'Booking Placed',
            subtitle: booking.createdAtLabel,
            done: true,
            color: colors.success,
          ),
          _TimelineStep(
            title: 'Slot Confirmed',
            subtitle: '${booking.dateLabel} · ${booking.timeSlot}',
            done: true,
            color: colors.success,
          ),
          _TimelineStep(
            title: 'Completed',
            subtitle: 'Finished cleanly',
            done: true,
            color: colors.success,
          ),
        ],
      BookingStatus.cancelled => [
          _TimelineStep(
            title: 'Booking Placed',
            subtitle: booking.createdAtLabel,
            done: true,
            color: colors.textMuted,
          ),
          _TimelineStep(
            title: 'Booking Cancelled',
            subtitle: booking.cancellationReason.isNotEmpty
                ? booking.cancellationReason
                : 'Cancelled by customer',
            done: true,
            color: colors.error,
          ),
        ],
    };

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.only(top: 3),
                    decoration: BoxDecoration(
                      color: steps[i].done
                          ? steps[i].color
                          : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(color: steps[i].color, width: 2),
                    ),
                  ),
                  if (i < steps.length - 1)
                    Container(
                      width: 2,
                      height: 30,
                      color: colors.border,
                    ),
                ],
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: i < steps.length - 1 ? AppSpacing.md : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].title,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: steps[i].done
                              ? context.colorScheme.onSurface
                              : colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        steps[i].subtitle,
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _TimelineStep {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.done,
    required this.color,
  });

  final String title;
  final String subtitle;
  final bool done;
  final Color color;
}

/// Shows a reason-based cancellation confirmation dialog.
/// Returns the chosen reason string if confirmed, or null if dismissed.
Future<String?> showCancelBookingDialog(
  BuildContext context, {
  required PetBooking booking,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _CancelBookingDialog(booking: booking),
  );
}

class _CancelBookingDialog extends StatefulWidget {
  const _CancelBookingDialog({required this.booking});

  final PetBooking booking;

  @override
  State<_CancelBookingDialog> createState() => _CancelBookingDialogState();
}

class _CancelBookingDialogState extends State<_CancelBookingDialog> {
  static const _reasons = [
    'Schedule conflict',
    'Pet unwell',
    'Changed address',
    'Found another slot',
  ];

  String _selectedReason = _reasons.first;
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Cancel ${widget.booking.bookingCode}?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select a reason to cancel ${widget.booking.serviceName} for ${widget.booking.petName}.',
              style: context.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs + 2,
              runSpacing: AppSpacing.xs,
              children: [
                for (final reason in _reasons)
                  ChoiceChip(
                    label: Text(reason),
                    selected: _selectedReason == reason,
                    onSelected: (_) => setState(() => _selectedReason = reason),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              hint: 'Additional note (optional)',
              controller: _noteCtrl,
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Keep Booking'),
        ),
        AppButton(
          label: 'Confirm Cancel',
          variant: AppButtonVariant.destructive,
          size: AppButtonSize.small,
          onPressed: () {
            final note = _noteCtrl.text.trim();
            final combined = note.isEmpty
                ? _selectedReason
                : '$_selectedReason — $note';
            Navigator.of(context).pop(combined);
          },
        ),
      ],
    );
  }
}

/// Modal sheet to reschedule an upcoming booking's date and time slot.
Future<void> showRescheduleBookingSheet(
  BuildContext context, {
  required PetBooking booking,
  required void Function(String dateLabel, String timeSlot) onSave,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => _RescheduleSheet(booking: booking, onSave: onSave),
  );
}

class _RescheduleSheet extends StatefulWidget {
  const _RescheduleSheet({required this.booking, required this.onSave});

  final PetBooking booking;
  final void Function(String dateLabel, String timeSlot) onSave;

  @override
  State<_RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<_RescheduleSheet> {
  static const _dates = ['Tomorrow', 'Sat, Jan 3', 'Sun, Jan 4', 'Mon, Jan 5'];
  static const _slots = ['09:30 AM', '11:00 AM', '02:30 PM', '04:30 PM'];

  late String _date;
  late String _slot;

  @override
  void initState() {
    super.initState();
    _date = _dates.contains(widget.booking.dateLabel)
        ? widget.booking.dateLabel
        : _dates.first;
    _slot = _slots.contains(widget.booking.timeSlot)
        ? widget.booking.timeSlot
        : _slots.first;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          Text(
            'Reschedule ${widget.booking.bookingCode}',
            style: context.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Select new date', style: context.textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final d in _dates)
                ChoiceChip(
                  label: Text(d),
                  selected: _date == d,
                  onSelected: (_) => setState(() => _date = d),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Select new time', style: context.textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final s in _slots)
                ChoiceChip(
                  label: Text(s),
                  selected: _slot == s,
                  onSelected: (_) => setState(() => _slot = s),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Update Appointment',
            isFullWidth: true,
            onPressed: () {
              widget.onSave(_date, _slot);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
