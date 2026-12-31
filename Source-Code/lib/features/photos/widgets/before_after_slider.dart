import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/grooming_photo_set.dart';

/// Renders either an uploaded memory image, a bundled asset image, or a clean
/// styled placeholder when no photo is present yet.
class GroomingPhotoImage extends StatelessWidget {
  const GroomingPhotoImage({
    super.key,
    required this.label,
    this.bytes,
    this.assetPath,
    this.isAfter = false,
  });

  final String label;
  final Uint8List? bytes;
  final String? assetPath;
  final bool isAfter;

  @override
  Widget build(BuildContext context) {
    if (bytes != null) {
      return Image.memory(
        bytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _placeholder(context),
      );
    }
    if (assetPath != null && assetPath!.isNotEmpty) {
      return Image.asset(
        assetPath!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _placeholder(context),
      );
    }
    return _placeholder(context);
  }

  Widget _placeholder(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: isAfter
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF3E311E), const Color(0xFF262220)]
                    : [const Color(0xFFF3E7CE), const Color(0xFFE7D3A6)],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF2E2A27), const Color(0xFF1F1C19)]
                    : [const Color(0xFFE8E2D7), const Color(0xFFD8D0C2)],
              ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isAfter ? Icons.auto_awesome_rounded : Icons.pets_rounded,
              size: 36,
              color: isAfter
                  ? AppColors.brass
                  : context.groomColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: context.textTheme.labelMedium?.copyWith(
                color: context.colorScheme.onSurface.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Interactive split-screen Before & After comparison slider.
class BeforeAfterSlider extends StatefulWidget {
  const BeforeAfterSlider({
    super.key,
    required this.photoSet,
    this.height = 300,
  });

  final GroomingPhotoSet photoSet;
  final double height;

  @override
  State<BeforeAfterSlider> createState() => _BeforeAfterSliderState();
}

class _BeforeAfterSliderState extends State<BeforeAfterSlider> {
  double _split = 0.5;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: SizedBox(
            height: widget.height,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final dividerX = (width * _split).clamp(0.0, width);

                return GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      _split = (_split + details.delta.dx / width)
                          .clamp(0.08, 0.92);
                    });
                  },
                  onTapDown: (details) {
                    setState(() {
                      _split = (details.localPosition.dx / width)
                          .clamp(0.08, 0.92);
                    });
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // After photo (base full layer)
                      GroomingPhotoImage(
                        label: 'After',
                        bytes: widget.photoSet.afterBytes,
                        assetPath: widget.photoSet.afterAsset,
                        isAfter: true,
                      ),
                      // Before photo (clipped left region)
                      ClipRect(
                        clipper: _LeftClipper(width: dividerX),
                        child: GroomingPhotoImage(
                          label: 'Before',
                          bytes: widget.photoSet.beforeBytes,
                          assetPath: widget.photoSet.beforeAsset,
                          isAfter: false,
                        ),
                      ),
                      // Before label pill
                      Positioned(
                        top: AppSpacing.md,
                        left: AppSpacing.md,
                        child: const _CornerLabel(text: 'BEFORE'),
                      ),
                      // After label pill
                      Positioned(
                        top: AppSpacing.md,
                        right: AppSpacing.md,
                        child: const _CornerLabel(text: 'AFTER', isAccent: true),
                      ),
                      // Vertical handle line
                      Positioned(
                        left: (dividerX - 1.5).clamp(0.0, width),
                        top: 0,
                        bottom: 0,
                        child: Container(width: 3, color: Colors.white),
                      ),
                      // Draggable knob
                      Positioned(
                        left: (dividerX - 20).clamp(0.0, width - 40),
                        top: (widget.height - 40) / 2,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.charcoal,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.brassLight,
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x40000000),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.compare_arrows_rounded,
                            size: 20,
                            color: AppColors.cream,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Text(
              'Before',
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
            Expanded(
              child: Slider(
                value: _split,
                min: 0.08,
                max: 0.92,
                activeColor: colors.accent,
                onChanged: (value) => setState(() => _split = value),
              ),
            ),
            Text(
              'After',
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Side-by-side static comparison card for Before and After photos.
class SideBySideComparison extends StatelessWidget {
  const SideBySideComparison({
    super.key,
    required this.photoSet,
    this.height = 200,
  });

  final GroomingPhotoSet photoSet;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: SizedBox(
              height: height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GroomingPhotoImage(
                    label: 'Before',
                    bytes: photoSet.beforeBytes,
                    assetPath: photoSet.beforeAsset,
                    isAfter: false,
                  ),
                  const Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: _CornerLabel(text: 'BEFORE'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: SizedBox(
              height: height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GroomingPhotoImage(
                    label: 'After',
                    bytes: photoSet.afterBytes,
                    assetPath: photoSet.afterAsset,
                    isAfter: true,
                  ),
                  const Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: _CornerLabel(text: 'AFTER', isAccent: true),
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

/// Gallery card summarizing a paired before-and-after grooming transformation.
class PhotoSetCard extends StatelessWidget {
  const PhotoSetCard({
    super.key,
    required this.photoSet,
    required this.onTap,
  });

  final GroomingPhotoSet photoSet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SideBySideComparison(photoSet: photoSet, height: 148),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                photoSet.petName,
                style: context.textTheme.titleMedium,
              ),
              StatusPill(
                label: photoSet.dateLabel,
                tone: StatusTone.neutral,
              ),
              if (photoSet.bookingCode != null)
                StatusPill(
                  label: photoSet.bookingCode!,
                  tone: StatusTone.info,
                ),
              if (photoSet.isSampleData)
                const StatusPill(
                  label: 'SAMPLE',
                  tone: StatusTone.warning,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            photoSet.serviceName,
            style: context.textTheme.titleSmall?.copyWith(
              color: colors.accent,
            ),
          ),
          if (photoSet.caption.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              photoSet.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _LeftClipper extends CustomClipper<Rect> {
  const _LeftClipper({required this.width});

  final double width;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(covariant _LeftClipper oldClipper) =>
      oldClipper.width != width;
}

class _CornerLabel extends StatelessWidget {
  const _CornerLabel({required this.text, this.isAccent = false});

  final String text;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 1,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: isAccent
            ? AppColors.brass.withValues(alpha: 0.92)
            : AppColors.charcoal.withValues(alpha: 0.80),
        borderRadius: AppRadii.full,
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
