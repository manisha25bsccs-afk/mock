import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../models/pet.dart';

/// Displays a pet's uploaded profile photo or styled editorial initial avatar.
class PetAvatar extends StatelessWidget {
  const PetAvatar({
    super.key,
    required this.name,
    required this.accentColorHex,
    this.photoBytes,
    this.size = 52,
    this.isCircular = false,
  });

  factory PetAvatar.fromPet(
    Pet pet, {
    Key? key,
    double size = 52,
    bool isCircular = false,
  }) {
    return PetAvatar(
      key: key,
      name: pet.name,
      accentColorHex: pet.accentColorHex,
      photoBytes: pet.photoBytes,
      size: size,
      isCircular: isCircular,
    );
  }

  final String name;
  final int accentColorHex;
  final Uint8List? photoBytes;
  final double size;
  final bool isCircular;

  @override
  Widget build(BuildContext context) {
    final accent = Color(accentColorHex);
    final initial = name.trim().isEmpty ? 'P' : name.trim()[0].toUpperCase();
    final radius = isCircular
        ? BorderRadius.circular(size)
        : BorderRadius.circular(size * 0.28);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        borderRadius: radius,
        border: Border.all(
          color: accent.withValues(alpha: 0.38),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: photoBytes != null
          ? Image.memory(
              photoBytes!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _fallback(context, initial, accent),
            )
          : _fallback(context, initial, accent),
    );
  }

  Widget _fallback(BuildContext context, String initial, Color accent) {
    return Center(
      child: Text(
        initial,
        style: context.textTheme.titleLarge?.copyWith(
          color: accent,
          fontSize: size * 0.40,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Interactive camera-overlay avatar picker header used inside [PetFormScreen].
class PetPhotoPicker extends StatelessWidget {
  const PetPhotoPicker({
    super.key,
    required this.name,
    required this.accentColorHex,
    required this.photoBytes,
    required this.onPickPhoto,
    required this.onRemovePhoto,
    required this.onSelectColor,
    required this.colorOptions,
  });

  final String name;
  final int accentColorHex;
  final Uint8List? photoBytes;
  final VoidCallback onPickPhoto;
  final VoidCallback onRemovePhoto;
  final ValueChanged<int> onSelectColor;
  final List<int> colorOptions;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            GestureDetector(
              onTap: onPickPhoto,
              child: PetAvatar(
                name: name,
                accentColorHex: accentColorHex,
                photoBytes: photoBytes,
                size: 100,
                isCircular: true,
              ),
            ),
            Material(
              color: context.colorScheme.primary,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPickPhoto,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: 18,
                    color: context.colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          alignment: WrapAlignment.center,
          children: [
            TextButton.icon(
              onPressed: onPickPhoto,
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: Text(photoBytes == null ? 'Upload Photo' : 'Change Photo'),
            ),
            if (photoBytes != null)
              TextButton.icon(
                onPressed: onRemovePhoto,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: colors.error,
                ),
                label: Text(
                  'Remove',
                  style: TextStyle(color: colors.error),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final hex in colorOptions)
              GestureDetector(
                onTap: () => onSelectColor(hex),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Color(hex),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: hex == accentColorHex
                          ? context.colorScheme.onSurface
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: hex == accentColorHex
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
