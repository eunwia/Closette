import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';

/// Playful 3D-inspired iOS-style wardrobe character on a soft mint clover.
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
          ink: colors.inkBlack,
          white: colors.creamBackground,
          skyBlue: colors.powderBlue,
          cobalt: colors.cobaltBlue,
          mint: colors.mintGreen,
          blush: colors.blushTint,
          coral: accentColor ?? colors.cherryRed,
        ),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  const _MascotPainter({
    required this.ink,
    required this.white,
    required this.skyBlue,
    required this.cobalt,
    required this.mint,
    required this.blush,
    required this.coral,
  });

  final Color ink;
  final Color white;
  final Color skyBlue;
  final Color cobalt;
  final Color mint;
  final Color blush;
  final Color coral;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.54);

    // Soft mint scalloped clover backdrop (matching reference iOS hero)
    final cloverPaint = Paint()..color = mint.withValues(alpha: 0.72);
    const lobes = 6;
    for (var i = 0; i < lobes; i++) {
      final angle = (i * 2 * math.pi) / lobes;
      final lobeCenter = Offset(
        center.dx + math.cos(angle) * w * 0.16,
        center.dy + math.sin(angle) * h * 0.16,
      );
      canvas.drawCircle(lobeCenter, w * 0.25, cloverPaint);
    }

    // Glossy 3D-style hanger hook
    final hookPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeCap = StrokeCap.round;
    final hookPath = Path()
      ..moveTo(w * 0.5, h * 0.26)
      ..lineTo(w * 0.5, h * 0.20)
      ..arcToPoint(
        Offset(w * 0.58, h * 0.11),
        radius: Radius.circular(w * 0.065),
        clockwise: true,
      )
      ..arcToPoint(
        Offset(w * 0.43, h * 0.12),
        radius: Radius.circular(w * 0.075),
        clockwise: false,
      );
    canvas.drawPath(hookPath, hookPaint);

    // 3D-shaded rounded garment buddy body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.57),
        width: w * 0.58,
        height: h * 0.50,
      ),
      Radius.circular(w * 0.24),
    );
    final bodyGradient = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.45),
        radius: 0.95,
        colors: [white, skyBlue.withValues(alpha: 0.85)],
      ).createShader(bodyRect.outerRect);
    canvas.drawRRect(bodyRect, bodyGradient);

    // Soft collar pill
    final collarRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.36),
        width: w * 0.34,
        height: h * 0.12,
      ),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(collarRect, Paint()..color = cobalt);

    // Expressive big eyes (3D toy look)
    final eyeWhite = Paint()..color = white;
    final eyePupil = Paint()..color = ink;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.42, h * 0.54),
        width: w * 0.09,
        height: h * 0.12,
      ),
      eyeWhite,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.58, h * 0.54),
        width: w * 0.09,
        height: h * 0.12,
      ),
      eyeWhite,
    );
    canvas.drawCircle(Offset(w * 0.43, h * 0.55), w * 0.032, eyePupil);
    canvas.drawCircle(Offset(w * 0.57, h * 0.55), w * 0.032, eyePupil);

    // Rosy blush
    final cheekPaint = Paint()..color = blush;
    canvas.drawCircle(Offset(w * 0.33, h * 0.61), w * 0.045, cheekPaint);
    canvas.drawCircle(Offset(w * 0.67, h * 0.61), w * 0.045, cheekPaint);

    // Tiny coral heart badge
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.70),
      w * 0.034,
      Paint()..color = coral,
    );
  }

  @override
  bool shouldRepaint(covariant _MascotPainter oldDelegate) => false;
}

/// Clean iOS-style empty state card with mascot, title, subtitle, and pill CTA.
class ClosetteEmptyState extends StatelessWidget {
  const ClosetteEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.mascotSize = 128,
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
        ).animate().fadeIn(duration: 260.ms),
      ),
    );
  }
}
