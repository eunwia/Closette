import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';

/// Cute hand-drawn style mascot placeholder (a cozy café hanger buddy with
/// tiny sparkles) that can be swapped with an SVG/PNG asset later.
class MascotIllustration extends StatelessWidget {
  const MascotIllustration({
    super.key,
    this.size = 120,
    this.accentColor,
  });

  final double size;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MascotPainter(
          outline: colors.softBrown,
          fill: colors.cardCream,
          blue: colors.powderBlue,
          deepBlue: colors.deepBlue,
          cherry: accentColor ?? colors.cherryRed,
          blush: colors.blushTint,
          butter: colors.butterTint,
        ),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  const _MascotPainter({
    required this.outline,
    required this.fill,
    required this.blue,
    required this.deepBlue,
    required this.cherry,
    required this.blush,
    required this.butter,
  });

  final Color outline;
  final Color fill;
  final Color blue;
  final Color deepBlue;
  final Color cherry;
  final Color blush;
  final Color butter;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft butter halo behind mascot
    final haloPaint = Paint()..color = butter.withValues(alpha: 0.7);
    canvas.drawCircle(Offset(w * 0.5, h * 0.55), w * 0.38, haloPaint);

    final stroke = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bodyFill = Paint()..color = fill;
    final blueFill = Paint()..color = blue;
    final blushFill = Paint()..color = blush;
    final cherryFill = Paint()..color = cherry;

    // Hanger hook on top
    final hookPath = Path()
      ..moveTo(w * 0.5, h * 0.25)
      ..lineTo(w * 0.5, h * 0.19)
      ..arcToPoint(
        Offset(w * 0.57, h * 0.11),
        radius: Radius.circular(w * 0.06),
        clockwise: true,
      )
      ..arcToPoint(
        Offset(w * 0.44, h * 0.12),
        radius: Radius.circular(w * 0.07),
        clockwise: false,
      );
    canvas.drawPath(hookPath, stroke);

    // Cute rounded garment/cloud body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.56),
        width: w * 0.62,
        height: h * 0.52,
      ),
      Radius.circular(w * 0.24),
    );
    canvas.drawRRect(bodyRect, bodyFill);
    canvas.drawRRect(bodyRect, stroke);

    // Powder-blue collar/bib
    final collarPath = Path()
      ..moveTo(w * 0.25, h * 0.42)
      ..quadraticBezierTo(w * 0.5, h * 0.54, w * 0.75, h * 0.42)
      ..quadraticBezierTo(w * 0.75, h * 0.31, w * 0.5, h * 0.30)
      ..quadraticBezierTo(w * 0.25, h * 0.31, w * 0.25, h * 0.42)
      ..close();
    canvas.drawPath(collarPath, blueFill);
    canvas.drawPath(collarPath, stroke);

    // Eyes
    final eyePaint = Paint()..color = outline;
    canvas.drawCircle(Offset(w * 0.40, h * 0.56), w * 0.028, eyePaint);
    canvas.drawCircle(Offset(w * 0.60, h * 0.56), w * 0.028, eyePaint);

    // Rosy cheeks
    canvas.drawCircle(Offset(w * 0.34, h * 0.61), w * 0.04, blushFill);
    canvas.drawCircle(Offset(w * 0.66, h * 0.61), w * 0.04, blushFill);

    // Tiny smile
    final smile = Path()
      ..moveTo(w * 0.46, h * 0.61)
      ..quadraticBezierTo(w * 0.50, h * 0.65, w * 0.54, h * 0.61);
    canvas.drawPath(smile, stroke);

    // Cherry heart button
    final heartCenter = Offset(w * 0.5, h * 0.72);
    canvas.drawCircle(heartCenter, w * 0.036, cherryFill);

    // Little sparkles
    _drawSparkle(canvas, Offset(w * 0.16, h * 0.28), w * 0.06, deepBlue);
    _drawSparkle(canvas, Offset(w * 0.84, h * 0.26), w * 0.05, cherry);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Color color) {
    final p = Paint()
      ..color = color
      ..strokeWidth = r * 0.35
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(c.dx - r, c.dy), Offset(c.dx + r, c.dy), p);
    canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy + r), p);
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) => false;
}

/// Friendly empty state card with mascot, title, subtitle, and optional CTA.
class ClosetteEmptyState extends StatelessWidget {
  const ClosetteEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.mascotSize = 116,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double mascotSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(ClosetteSpacing.xl),
        child: Container(
          padding: const EdgeInsets.all(ClosetteSpacing.xl),
          decoration: BoxDecoration(
            color: colors.cardCream,
            borderRadius: BorderRadius.circular(ClosetteRadii.xl),
            border: Border.all(color: colors.softBrown, width: 1.4),
            boxShadow: [
              BoxShadow(
                color: colors.warmShadow,
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MascotIllustration(size: mascotSize)
                  .animate()
                  .fadeIn(duration: 280.ms)
                  .moveY(begin: 6, end: 0, duration: 350.ms),
              const SizedBox(height: ClosetteSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: ClosetteSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.softBrownMuted,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: ClosetteSpacing.lg),
                ElevatedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ).animate().fadeIn(duration: 300.ms).scale(
              begin: const Offset(0.96, 0.96),
              end: const Offset(1, 1),
              duration: 300.ms,
            ),
      ),
    );
  }
}
