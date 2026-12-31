import 'dart:convert';
import 'dart:typed_data';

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

/// Screen for uploading a new Before & After photo pair and linking it to a
/// pet profile and optional booking record.
class UploadPhotoScreen extends ConsumerStatefulWidget {
  const UploadPhotoScreen({
    super.key,
    this.initialPetId,
    this.initialBookingId,
  });

  final String? initialPetId;
  final String? initialBookingId;

  @override
  ConsumerState<UploadPhotoScreen> createState() => _UploadPhotoScreenState();
}

class _UploadPhotoScreenState extends ConsumerState<UploadPhotoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _serviceCtrl = TextEditingController(text: 'Signature Full Groom');
  final _captionCtrl = TextEditingController();
  final _picker = ImagePicker();

  String? _selectedPetId;
  String? _selectedBookingId;
  Uint8List? _beforeBytes;
  String? _beforeBase64;
  Uint8List? _afterBytes;
  String? _afterBase64;

  @override
  void initState() {
    super.initState();
    final homeState = ref.read(homeControllerProvider);
    _selectedPetId = widget.initialPetId ??
        (homeState.pets.isNotEmpty ? homeState.pets.first.id : null);
    _selectedBookingId = widget.initialBookingId;

    if (_selectedBookingId != null) {
      final booking = homeState.bookingById(_selectedBookingId!);
      if (booking != null) {
        _serviceCtrl.text = booking.serviceName;
        for (final pet in homeState.pets) {
          if (pet.name.toLowerCase() == booking.petName.toLowerCase()) {
            _selectedPetId = pet.id;
            break;
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _serviceCtrl.dispose();
    _captionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isAfter) async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 78,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        if (isAfter) {
          _afterBytes = bytes;
          _afterBase64 = base64Encode(bytes);
        } else {
          _beforeBytes = bytes;
          _beforeBase64 = base64Encode(bytes);
        }
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open photo picker on this device.'),
        ),
      );
    }
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final homeState = ref.read(homeControllerProvider);
    final pet = _selectedPetId == null ? null : homeState.petById(_selectedPetId!);
    if (pet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a pet first.')),
      );
      return;
    }

    final booking = _selectedBookingId == null
        ? null
        : homeState.bookingById(_selectedBookingId!);

    final created = ref.read(groomingPhotosProvider.notifier).addPhotoSet(
          petId: pet.id,
          petName: pet.name,
          bookingId: booking?.id,
          bookingCode: booking?.bookingCode,
          serviceName: _serviceCtrl.text.trim(),
          dateLabel: 'Dec 31, 2026',
          caption: _captionCtrl.text.trim(),
          beforeBase64: _beforeBase64,
          afterBase64: _afterBase64,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved photo set for ${pet.name}!')),
    );
    context.pushReplacement('/photos/${created.id}');
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeControllerProvider);
    final pets = homeState.pets;
    final bookings = homeState.bookings;
    final colors = context.groomColors;

    return ResponsiveFrame(
      child: Scaffold(
        appBar: AppTopBar(
          title: 'Upload Grooming Photos',
          subtitle: 'Before & after transformation',
          showDivider: true,
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/photos'),
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            children: [
              // Before & After pickers
              Row(
                children: [
                  Expanded(
                    child: _PhotoUploadSlot(
                      label: 'Before Photo',
                      bytes: _beforeBytes,
                      isAfter: false,
                      onTap: () => _pickImage(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _PhotoUploadSlot(
                      label: 'After Photo',
                      bytes: _afterBytes,
                      isAfter: true,
                      onTap: () => _pickImage(true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              Text(
                'Photos are stored locally on this device. You can also save now and upload/replace later.',
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Associate Pet
              Text(
                'Associate Pet',
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: pets.any((p) => p.id == _selectedPetId)
                    ? _selectedPetId
                    : (pets.isNotEmpty ? pets.first.id : null),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.pets_rounded, size: 19),
                ),
                items: [
                  for (final pet in pets)
                    DropdownMenuItem(
                      value: pet.id,
                      child: Text('${pet.name} (${pet.breed})'),
                    ),
                ],
                onChanged: (value) => setState(() => _selectedPetId = value),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Associate Booking (optional)
              Text(
                'Link Booking (Optional)',
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: bookings.any((b) => b.id == _selectedBookingId)
                    ? _selectedBookingId
                    : null,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.calendar_month_rounded, size: 19),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('No linked booking'),
                  ),
                  for (final booking in bookings)
                    DropdownMenuItem<String?>(
                      value: booking.id,
                      child: Text(
                        '${booking.bookingCode} · ${booking.petName} · ${booking.serviceName}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() {
                  _selectedBookingId = value;
                  if (value != null) {
                    final matched = homeState.bookingById(value);
                    if (matched != null) {
                      _serviceCtrl.text = matched.serviceName;
                    }
                  }
                }),
              ),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: 'Service Name',
                hint: 'e.g., Signature Full Groom',
                controller: _serviceCtrl,
                prefixIcon: Icons.content_cut_rounded,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter service name'
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),

              AppTextField(
                label: 'Caption / Grooming Notes (Optional)',
                hint: 'Describe the trim, finish, or coat improvement...',
                controller: _captionCtrl,
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.xxl),

              AppButton(
                label: 'Save to Gallery',
                leadingIcon: Icons.check_rounded,
                isFullWidth: true,
                size: AppButtonSize.large,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoUploadSlot extends StatelessWidget {
  const _PhotoUploadSlot({
    required this.label,
    required this.bytes,
    required this.isAfter,
    required this.onTap,
  });

  final String label;
  final Uint8List? bytes;
  final bool isAfter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs + 2),
        GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: Container(
              height: 158,
              decoration: BoxDecoration(
                border: Border.all(color: colors.border),
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GroomingPhotoImage(
                    label: bytes == null ? 'Tap to upload' : label,
                    bytes: bytes,
                    isAfter: isAfter,
                  ),
                  Positioned(
                    right: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.charcoal.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_a_photo_rounded,
                        size: 16,
                        color: AppColors.cream,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
