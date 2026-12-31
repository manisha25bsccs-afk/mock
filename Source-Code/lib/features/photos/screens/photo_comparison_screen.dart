import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../home/controllers/home_controller.dart';
import '../controllers/grooming_photos_controller.dart';
import '../widgets/before_after_slider.dart';

/// Interactive Before & After comparison view with slider/side-by-side modes,
/// photo replacement, and links to the associated pet and booking records.
class PhotoComparisonScreen extends ConsumerStatefulWidget {
  const PhotoComparisonScreen({super.key, required this.photoSetId});

  final String photoSetId;

  @override
  ConsumerState<PhotoComparisonScreen> createState() =>
      _PhotoComparisonScreenState();
}

class _PhotoComparisonScreenState extends ConsumerState<PhotoComparisonScreen> {
  final _picker = ImagePicker();
  int _viewMode = 0; // 0 = Slider, 1 = Side by Side

  Future<void> _replacePhoto(bool isAfter) async {
    final current =
        ref.read(groomingPhotosProvider.notifier).byId(widget.photoSetId);
    if (current == null) return;

    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 78,
      );
      if (picked == null) return;
      final encoded = base64Encode(await picked.readAsBytes());
      if (!mounted) return;
      ref.read(groomingPhotosProvider.notifier).updatePhotoSet(
            isAfter
                ? current.copyWith(afterBase64: encoded, isSampleData: false)
                : current.copyWith(beforeBase64: encoded, isSampleData: false),
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${isAfter ? 'After' : 'Before'} photo updated.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open photo picker on this device.'),
        ),
      );
    }
  }

  Future<void> _confirmDelete(String petName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete photo set?'),
        content: Text(
          'Remove this before-and-after comparison from $petName’s gallery?',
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

    if (confirmed == true && mounted) {
      ref
          .read(groomingPhotosProvider.notifier)
          .removePhotoSet(widget.photoSetId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo set deleted.')),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/photos');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoSet = ref
        .watch(groomingPhotosProvider)
        .where((p) => p.id == widget.photoSetId)
        .firstOrNull;
    final colors = context.groomColors;

    if (photoSet == null) {
      return ResponsiveFrame(
        child: Scaffold(
          appBar: AppTopBar(
            title: 'Comparison',
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/photos'),
            ),
          ),
          body: EmptyStateView(
            icon: Icons.broken_image_outlined,
            title: 'Photo set not found',
            message: 'Return to Grooming Photos to browse the gallery.',
            actionLabel: 'Open Gallery',
            onActionTap: () => context.go('/photos'),
          ),
        ),
      );
    }

    final linkedPet =
        ref.watch(homeControllerProvider).petById(photoSet.petId);
    final linkedBooking = photoSet.bookingId == null
        ? null
        : ref.watch(homeControllerProvider).bookingById(photoSet.bookingId!);

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: '${photoSet.petName} · Before & After',
          subtitle: photoSet.dateLabel,
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/photos'),
          ),
          actions: [
            IconButton(
              tooltip: 'Delete photo set',
              icon: Icon(Icons.delete_outline_rounded, color: colors.error),
              onPressed: () => _confirmDelete(photoSet.petName),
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
            // View mode switch
            AppSegmentedTabs(
              labels: const ['Split Slider', 'Side by Side'],
              selectedIndex: _viewMode,
              onChanged: (i) => setState(() => _viewMode = i),
            ),
            const SizedBox(height: AppSpacing.lg),

            if (_viewMode == 0)
              BeforeAfterSlider(photoSet: photoSet, height: 320)
            else
              SideBySideComparison(photoSet: photoSet, height: 240),

            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Replace Before',
                    variant: AppButtonVariant.outlined,
                    size: AppButtonSize.small,
                    leadingIcon: Icons.photo_outlined,
                    onPressed: () => _replacePhoto(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: 'Replace After',
                    variant: AppButtonVariant.outlined,
                    size: AppButtonSize.small,
                    leadingIcon: Icons.auto_awesome_outlined,
                    onPressed: () => _replacePhoto(true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),

            // Details card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.xs + 2,
                    runSpacing: AppSpacing.xs,
                    children: [
                      StatusPill(
                        label: photoSet.dateLabel,
                        tone: StatusTone.neutral,
                      ),
                      if (photoSet.isSampleData)
                        const StatusPill(
                          label: 'SAMPLE PHOTO',
                          tone: StatusTone.warning,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    photoSet.serviceName,
                    style: context.textTheme.titleLarge,
                  ),
                  if (photoSet.caption.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      photoSet.caption,
                      style: context.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Associated Records
            const SectionHeader(title: 'Linked Records'),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.pets_rounded, color: colors.accent),
                    title: Text(linkedPet?.name ?? photoSet.petName),
                    subtitle: Text(
                      linkedPet != null
                          ? '${linkedPet.breed} · ${linkedPet.ageLabel}'
                          : 'View pet profile',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/pets/${photoSet.petId}'),
                  ),
                  if (photoSet.bookingId != null) ...[
                    Divider(height: 1, color: colors.border),
                    ListTile(
                      leading: Icon(
                        Icons.calendar_month_rounded,
                        color: colors.accent,
                      ),
                      title: Text(
                        photoSet.bookingCode ??
                            linkedBooking?.bookingCode ??
                            'Booking',
                      ),
                      subtitle: Text(
                        linkedBooking != null
                            ? '${linkedBooking.serviceName} · ${linkedBooking.dateLabel}'
                            : 'View linked booking details',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          context.push('/bookings/${photoSet.bookingId}'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
