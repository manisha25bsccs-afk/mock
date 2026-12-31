import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../../models/arrival_tracking.dart';

/// Offline-safe stylized city map visualizing simulated groomer movement.
///
/// Always displays a prominent `SIMULATED MAP` overlay so users know live GPS
/// telemetry is not yet connected.
class SimulatedMapView extends StatefulWidget {
  const SimulatedMapView({
    super.key,
    required this.trackingState,
    required this.destinationLabel,
  });

  final ArrivalTrackingState trackingState;
  final String destinationLabel;

  @override
  State<SimulatedMapView> createState() => _SimulatedMapViewState();
}

class _SimulatedMapViewState extends State<SimulatedMapView> {
  double _zoom = 1.0;

  void _zoomIn() => setState(() => _zoom = (_zoom + 0.15).clamp(0.85, 1.45));
  void _zoomOut() => setState(() => _zoom = (_zoom - 0.15).clamp(0.85, 1.45));
  void _recenter() => setState(() => _zoom = 1.0);

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;
    final isDark = context.theme.brightness == Brightness.dark;
    final state = widget.trackingState;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: Container(
        height: 272,
        decoration: BoxDecoration(
          border: Border.all(color: colors.border),
          borderRadius: BorderRadius.circular(AppRadii.xl),
          color: isDark ? const Color(0xFF211E1B) : const Color(0xFFEDE7DC),
        ),
        child: Stack(
          children: [
            // Painted city map & route
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: state.routeProgress),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeInOutCubic,
                builder: (context, progress, _) {
                  return Transform.scale(
                    scale: _zoom,
                    child: CustomPaint(
                      painter: _SimulatedRouteMapPainter(
                        progress: progress,
                        isDark: isDark,
                        accentColor: colors.accent,
                        successColor: colors.success,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Top-left Simulation Watermark Pill
            Positioned(
              top: AppSpacing.md,
              left: AppSpacing.md,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs + 1,
                ),
                decoration: BoxDecoration(
                  color: colors.warningTint,
                  borderRadius: AppRadii.full,
                  border: Border.all(
                    color: colors.warning.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.science_outlined,
                      size: 13,
                      color: colors.warning,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'SIMULATED GPS',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colors.warning,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Top-right Live Map Controls
            Positioned(
              top: AppSpacing.md,
              right: AppSpacing.md,
              child: Column(
                children: [
                  _MapControlButton(
                    tooltip: 'Zoom in',
                    icon: Icons.add_rounded,
                    onTap: _zoomIn,
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  _MapControlButton(
                    tooltip: 'Zoom out',
                    icon: Icons.remove_rounded,
                    onTap: _zoomOut,
                  ),
                  const SizedBox(height: AppSpacing.xs + 2),
                  _MapControlButton(
                    tooltip: 'Recenter map',
                    icon: Icons.my_location_rounded,
                    onTap: _recenter,
                  ),
                ],
              ),
            ),

            // Bottom floating ETA & Legend Bar
            Positioned(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.md,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm + 2,
                ),
                decoration: BoxDecoration(
                  color: colors.cardSurface.withValues(alpha: 0.94),
                  borderRadius: AppRadii.button,
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      state.stage.isLast
                          ? Icons.check_circle_rounded
                          : Icons.local_shipping_rounded,
                      size: 18,
                      color:
                          state.stage.isLast ? colors.success : colors.accent,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.stage.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: context.colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            widget.destinationLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusPill(
                      label: state.etaDisplay,
                      tone: state.stage.isLast
                          ? StatusTone.success
                          : StatusTone.accent,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.groomColors;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.cardSurface.withValues(alpha: 0.94),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm + 2),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.sm + 2),
          onTap: onTap,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              icon,
              size: 18,
              color: context.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _SimulatedRouteMapPainter extends CustomPainter {
  _SimulatedRouteMapPainter({
    required this.progress,
    required this.isDark,
    required this.accentColor,
    required this.successColor,
  });

  final double progress;
  final bool isDark;
  final Color accentColor;
  final Color successColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDark ? const Color(0xFF211E1B) : const Color(0xFFEDE7DC);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Subtle city blocks
    final blockPaint = Paint()
      ..color = isDark ? const Color(0xFF2A2622) : const Color(0xFFE3DACB);
    final parkPaint = Paint()
      ..color = isDark ? const Color(0xFF1F3329) : const Color(0xFFCDE2D2);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.06, size.height * 0.14, size.width * 0.20,
            size.height * 0.22),
        const Radius.circular(8),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.62, size.height * 0.48, size.width * 0.24,
            size.height * 0.20),
        const Radius.circular(8),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.34, size.height * 0.12, size.width * 0.22,
            size.height * 0.16),
        const Radius.circular(6),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.12, size.height * 0.50, size.width * 0.26,
            size.height * 0.20),
        const Radius.circular(6),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.64, size.height * 0.16, size.width * 0.22,
            size.height * 0.20),
        const Radius.circular(6),
      ),
      blockPaint,
    );

    // Street grid
    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF39332E) : const Color(0xFFFBF8F3)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final minorRoadPaint = Paint()
      ..color = isDark ? const Color(0xFF302B27) : const Color(0xFFF5EFE5)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(0, size.height * 0.38),
      Offset(size.width, size.height * 0.34),
      roadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.68),
      Offset(size.width, size.height * 0.64),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.28, 0),
      Offset(size.width * 0.33, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.58, 0),
      Offset(size.width * 0.61, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.85, 0),
      Offset(size.width * 0.83, size.height),
      minorRoadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.15),
      Offset(size.width, size.height * 0.12),
      minorRoadPaint,
    );

    // Simulated Route Curve (Studio -> Customer Home)
    final start = Offset(size.width * 0.16, size.height * 0.62);
    final end = Offset(size.width * 0.80, size.height * 0.30);
    final routePath = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        size.width * 0.36,
        size.height * 0.62,
        size.width * 0.42,
        size.height * 0.32,
        size.width * 0.58,
        size.height * 0.35,
      )
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.36,
        end.dx,
        end.dy,
      );

    final metric = routePath.computeMetrics().first;

    // Draw dashed full route (remaining)
    final dashPaint = Paint()
      ..color = isDark
          ? AppColors.cream.withValues(alpha: 0.28)
          : AppColors.charcoal.withValues(alpha: 0.26)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const dashLength = 7.0;
    const dashGap = 6.0;
    double distance = 0;
    while (distance < metric.length) {
      final next = (distance + dashLength).clamp(0.0, metric.length);
      canvas.drawPath(metric.extractPath(distance, next), dashPaint);
      distance += dashLength + dashGap;
    }

    // Draw solid traversed path
    final activeLen = metric.length * progress.clamp(0.0, 1.0);
    final activePaint = Paint()
      ..color = progress >= 0.99 ? successColor : accentColor
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    if (activeLen > 0) {
      canvas.drawPath(metric.extractPath(0, activeLen), activePaint);
    }

    // Start Studio Pin
    canvas.drawCircle(
      start,
      9,
      Paint()..color = isDark ? AppColors.cream : AppColors.charcoal,
    );
    canvas.drawCircle(
      start,
      4.5,
      Paint()..color = accentColor,
    );

    // Destination Home Pin
    canvas.drawCircle(
      end,
      14,
      Paint()..color = successColor.withValues(alpha: 0.22),
    );
    canvas.drawCircle(end, 8.5, Paint()..color = successColor);
    canvas.drawCircle(end, 3.8, Paint()..color = Colors.white);

    // Moving Groomer Van Marker
    final tangent = metric.getTangentForOffset(activeLen);
    final markerPos = tangent?.position ?? start;

    canvas.drawCircle(
      markerPos,
      20,
      Paint()
        ..color = (progress >= 0.99 ? successColor : accentColor)
            .withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      markerPos,
      12,
      Paint()..color = AppColors.charcoal,
    );
    canvas.drawCircle(
      markerPos,
      12,
      Paint()
        ..color = progress >= 0.99 ? successColor : accentColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      markerPos,
      4.5,
      Paint()..color = progress >= 0.99 ? successColor : AppColors.brassLight,
    );
  }

  @override
  bool shouldRepaint(covariant _SimulatedRouteMapPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDark != isDark ||
        oldDelegate.accentColor != accentColor;
  }
}
