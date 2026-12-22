import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants.dart';
import '../../../../core/theme.dart';
import '../../../../data/models/clothing_item_model.dart';

/// Body size / proportion presets for the 2D Mannequin canvas.
enum MannequinSize {
  slim(
    'Slim',
    widthFactor: 0.84,
    waistFactor: 0.78,
    hipFactor: 0.86,
    limbFactor: 0.84,
  ),
  regular(
    'Regular',
    widthFactor: 1.00,
    waistFactor: 1.00,
    hipFactor: 1.00,
    limbFactor: 1.00,
  ),
  curvy(
    'Curvy',
    widthFactor: 1.14,
    waistFactor: 1.06,
    hipFactor: 1.24,
    limbFactor: 1.12,
  ),
  chubby(
    'Chubby',
    widthFactor: 1.28,
    waistFactor: 1.34,
    hipFactor: 1.36,
    limbFactor: 1.26,
  );

  const MannequinSize(
    this.label, {
    required this.widthFactor,
    required this.waistFactor,
    required this.hipFactor,
    required this.limbFactor,
  });

  final String label;
  final double widthFactor;
  final double waistFactor;
  final double hipFactor;
  final double limbFactor;
}

/// Interactive 100% offline 2D mannequin try-on canvas.
///
/// Layers the selected [bottomItem] and [topItem] over a proportional
/// studio mannequin whose [MannequinSize] can be customized.
/// Supports dragging and pinching each garment layer to fine-tune the fit.
class ModelTryOnCanvas extends StatefulWidget {
  const ModelTryOnCanvas({
    super.key,
    required this.topItem,
    required this.bottomItem,
    required this.topCount,
    required this.bottomCount,
    required this.topLocked,
    required this.bottomLocked,
    required this.onPrevTop,
    required this.onNextTop,
    required this.onPrevBottom,
    required this.onNextBottom,
    required this.onToggleLockTop,
    required this.onToggleLockBottom,
  });

  final ClothingItemModel? topItem;
  final ClothingItemModel? bottomItem;
  final int topCount;
  final int bottomCount;
  final bool topLocked;
  final bool bottomLocked;
  final VoidCallback onPrevTop;
  final VoidCallback onNextTop;
  final VoidCallback onPrevBottom;
  final VoidCallback onNextBottom;
  final VoidCallback onToggleLockTop;
  final VoidCallback onToggleLockBottom;

  @override
  State<ModelTryOnCanvas> createState() => _ModelTryOnCanvasState();
}

class _ModelTryOnCanvasState extends State<ModelTryOnCanvas> {
  MannequinSize _size = MannequinSize.regular;

  // Canvas zoom & garment layer order
  double _canvasZoom = 1.0;
  bool _bottomOnTop = false;

  // Per-garment interactive offset & scale
  Offset _topOffset = Offset.zero;
  double _topScale = 1.0;
  Offset _bottomOffset = Offset.zero;
  double _bottomScale = 1.0;

  // Gesture tracking
  double _baseScale = 1.0;
  Offset _baseFocal = Offset.zero;
  Offset _startOffset = Offset.zero;
  ClothingCategory? _activeLayer;

  void _resetFit() {
    HapticFeedback.selectionClick();
    setState(() {
      _topOffset = Offset.zero;
      _topScale = 1.0;
      _bottomOffset = Offset.zero;
      _bottomScale = 1.0;
      _canvasZoom = 1.0;
      _bottomOnTop = false;
      _activeLayer = null;
    });
  }

  void _toggleLayerOrder() {
    HapticFeedback.selectionClick();
    setState(() => _bottomOnTop = !_bottomOnTop);
  }

  void _openSizePicker() {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) {
        final colors = ctx.closetteColors;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(ClosetteSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Mannequin Size',
                  style: ctx.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClosetteSpacing.xs),
                Text(
                  'Choose the body proportions for your studio mannequin',
                  style: ctx.textTheme.bodySmall?.copyWith(
                    color: colors.softBrownMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClosetteSpacing.lg),
                Wrap(
                  spacing: ClosetteSpacing.sm,
                  runSpacing: ClosetteSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: MannequinSize.values.map((size) {
                    final selected = _size == size;
                    return ChoiceChip(
                      label: Text(size.label),
                      selected: selected,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _size = size);
                        Navigator.of(ctx).pop();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: ClosetteSpacing.sm),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ClosetteSpacing.lg),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.cardCream,
              colors.creamBackground,
            ],
          ),
          borderRadius: BorderRadius.circular(ClosetteRadii.xl),
          border: Border.all(color: colors.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;

            return Stack(
              children: [
                // Main zoomable stage
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      if (_activeLayer != null) {
                        setState(() => _activeLayer = null);
                      }
                    },
                    child: Transform.scale(
                      scale: _canvasZoom,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Studio floor pedestal ring
                          Positioned(
                            bottom: height * 0.055,
                            child: Container(
                              width: width * 0.48,
                              height: height * 0.065,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.elliptical(width * 0.48, height * 0.065),
                                ),
                                border: Border.all(
                                  color: colors.softBrownMuted
                                      .withValues(alpha: 0.25),
                                  width: 1.5,
                                ),
                                gradient: RadialGradient(
                                  colors: [
                                    colors.warmShadow.withValues(alpha: 0.14),
                                    colors.warmShadow.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Studio mannequin silhouette
                          Positioned.fill(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: height * 0.06,
                              ),
                              child: CustomPaint(
                                painter: _MannequinPainter(
                                  mannequinSize: _size,
                                  lineColor: colors.inkBlack
                                      .withValues(alpha: 0.16),
                                ),
                              ),
                            ),
                          ),

                          // Garment layers ordered by _bottomOnTop
                          if (_bottomOnTop) ...[
                            if (widget.topItem != null)
                              _buildDraggableGarment(
                                item: widget.topItem!,
                                category: ClothingCategory.top,
                                baseTop: height * 0.22,
                                baseWidth: width *
                                    0.42 *
                                    _size.widthFactor.clamp(0.92, 1.18),
                                baseHeight: height * 0.28,
                                offset: _topOffset,
                                scale: _topScale,
                              ),
                            if (widget.bottomItem != null)
                              _buildDraggableGarment(
                                item: widget.bottomItem!,
                                category: ClothingCategory.bottom,
                                baseTop: height * 0.43,
                                baseWidth: width *
                                    0.40 *
                                    _size.hipFactor.clamp(0.92, 1.18),
                                baseHeight: height * 0.36,
                                offset: _bottomOffset,
                                scale: _bottomScale,
                              ),
                          ] else ...[
                            if (widget.bottomItem != null)
                              _buildDraggableGarment(
                                item: widget.bottomItem!,
                                category: ClothingCategory.bottom,
                                baseTop: height * 0.43,
                                baseWidth: width *
                                    0.40 *
                                    _size.hipFactor.clamp(0.92, 1.18),
                                baseHeight: height * 0.36,
                                offset: _bottomOffset,
                                scale: _bottomScale,
                              ),
                            if (widget.topItem != null)
                              _buildDraggableGarment(
                                item: widget.topItem!,
                                category: ClothingCategory.top,
                                baseTop: height * 0.22,
                                baseWidth: width *
                                    0.42 *
                                    _size.widthFactor.clamp(0.92, 1.18),
                                baseHeight: height * 0.28,
                                offset: _topOffset,
                                scale: _topScale,
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // Top-left: Mannequin size selector + Layer order toggle
                Positioned(
                  top: ClosetteSpacing.md,
                  left: ClosetteSpacing.md,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MannequinSizeChip(
                        label: _size.label,
                        onTap: _openSizePicker,
                      ),
                      const SizedBox(width: ClosetteSpacing.xs),
                      _LayerOrderChip(
                        bottomOnTop: _bottomOnTop,
                        onTap: _toggleLayerOrder,
                      ),
                    ],
                  ),
                ),

                // Top-right: Reset fit & zoom controls
                Positioned(
                  top: ClosetteSpacing.md,
                  right: ClosetteSpacing.md,
                  child: Column(
                    children: [
                      _StageIconButton(
                        icon: Icons.add_rounded,
                        tooltip: 'Zoom in',
                        onTap: () => setState(() {
                          _canvasZoom = (_canvasZoom + 0.12).clamp(0.85, 1.5);
                        }),
                      ),
                      const SizedBox(height: ClosetteSpacing.xs),
                      _StageIconButton(
                        icon: Icons.remove_rounded,
                        tooltip: 'Zoom out',
                        onTap: () => setState(() {
                          _canvasZoom = (_canvasZoom - 0.12).clamp(0.85, 1.5);
                        }),
                      ),
                      const SizedBox(height: ClosetteSpacing.xs),
                      _StageIconButton(
                        icon: Icons.restart_alt_rounded,
                        tooltip: 'Reset fit',
                        onTap: _resetFit,
                      ),
                    ],
                  ),
                ),

                // Left floating callout: Top item switcher
                if (widget.topItem != null)
                  Positioned(
                    left: ClosetteSpacing.sm,
                    top: height * 0.30,
                    child: _GarmentCalloutPill(
                      label: widget.topItem!.subtype,
                      canCycle: widget.topCount > 1 && !widget.topLocked,
                      isLocked: widget.topLocked,
                      isSelected: _activeLayer == ClothingCategory.top,
                      onTap: () => setState(() {
                        _activeLayer = _activeLayer == ClothingCategory.top
                            ? null
                            : ClothingCategory.top;
                      }),
                      onPrev: widget.onPrevTop,
                      onNext: widget.onNextTop,
                      onToggleLock: widget.onToggleLockTop,
                    ),
                  ),

                // Right floating callout: Bottom item switcher
                if (widget.bottomItem != null)
                  Positioned(
                    right: ClosetteSpacing.sm,
                    bottom: height * 0.18,
                    child: _GarmentCalloutPill(
                      label: widget.bottomItem!.subtype,
                      canCycle: widget.bottomCount > 1 && !widget.bottomLocked,
                      isLocked: widget.bottomLocked,
                      isSelected: _activeLayer == ClothingCategory.bottom,
                      onTap: () => setState(() {
                        _activeLayer = _activeLayer == ClothingCategory.bottom
                            ? null
                            : ClothingCategory.bottom;
                      }),
                      onPrev: widget.onPrevBottom,
                      onNext: widget.onNextBottom,
                      onToggleLock: widget.onToggleLockBottom,
                    ),
                  ),

                // Subtle gesture hint at bottom
                Positioned(
                  bottom: ClosetteSpacing.sm,
                  left: ClosetteSpacing.md,
                  right: ClosetteSpacing.md,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClosetteSpacing.md,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.creamBackground.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                      ),
                      child: Text(
                        'Drag or pinch clothes to adjust fit',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.softBrownMuted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDraggableGarment({
    required ClothingItemModel item,
    required ClothingCategory category,
    required double baseTop,
    required double baseWidth,
    required double baseHeight,
    required Offset offset,
    required double scale,
  }) {
    final isTop = category == ClothingCategory.top;
    final isLocked = isTop ? widget.topLocked : widget.bottomLocked;
    final isSelected = !isLocked && _activeLayer == category;
    final colors = context.closetteColors;
    final file = File(item.imagePath);
    final hasFile = item.imagePath.isNotEmpty && file.existsSync();

    return Positioned(
      top: baseTop + offset.dy,
      child: IgnorePointer(
        ignoring: isLocked,
        child: Transform.translate(
          offset: Offset(offset.dx, 0),
          child: Transform.scale(
            scale: scale,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                if (isLocked) return;
                HapticFeedback.selectionClick();
                setState(() {
                  _activeLayer = isSelected ? null : category;
                });
              },
              onScaleStart: (details) {
                if (isLocked) return;
                setState(() => _activeLayer = category);
                _baseScale = isTop ? _topScale : _bottomScale;
                _startOffset = isTop ? _topOffset : _bottomOffset;
                _baseFocal = details.focalPoint;
              },
              onScaleUpdate: (details) {
                if (isLocked) return;
                final delta = (details.focalPoint - _baseFocal) / _canvasZoom;
                // Boost pinch sensitivity so small finger movements scale smoothly.
                final boostedScale = 1.0 + (details.scale - 1.0) * 1.65;
                final nextScale =
                    (_baseScale * boostedScale).clamp(0.45, 2.4);
                setState(() {
                  if (isTop) {
                    _topOffset = _startOffset + delta;
                    _topScale = nextScale;
                  } else {
                    _bottomOffset = _startOffset + delta;
                    _bottomScale = nextScale;
                  }
                });
              },
              child: Container(
                width: baseWidth,
                height: baseHeight,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(ClosetteRadii.md),
                  border: isSelected
                      ? Border.all(
                          color: colors.cobaltBlue,
                          width: 1.5,
                        )
                      : null,
                ),
                child: RepaintBoundary(
                  child: hasFile
                      ? Image.file(
                          file,
                          fit: BoxFit.contain,
                        )
                      : Center(
                          child: Container(
                            padding: const EdgeInsets.all(ClosetteSpacing.md),
                            decoration: BoxDecoration(
                              color:
                                  colors.creamBackground.withValues(alpha: 0.9),
                              borderRadius:
                                  BorderRadius.circular(ClosetteRadii.md),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.checkroom_rounded,
                                  color: colors.softBrownMuted,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.subtype,
                                  style: context.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MannequinSizeChip extends StatelessWidget {
  const _MannequinSizeChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return Material(
      color: colors.creamBackground.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(ClosetteRadii.pill),
      elevation: 1,
      shadowColor: colors.warmShadow,
      child: InkWell(
        borderRadius: BorderRadius.circular(ClosetteRadii.pill),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ClosetteSpacing.md,
            vertical: ClosetteSpacing.xs + 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.accessibility_new_rounded,
                size: 16,
                color: colors.cobaltBlue,
              ),
              const SizedBox(width: ClosetteSpacing.xs),
              Text(
                label,
                style: context.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.inkBlack,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: colors.softBrownMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LayerOrderChip extends StatelessWidget {
  const _LayerOrderChip({
    required this.bottomOnTop,
    required this.onTap,
  });

  final bool bottomOnTop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return Tooltip(
      message: bottomOnTop
          ? 'Bottom is in front (tap to put Top in front)'
          : 'Top is in front (tap to bring Bottom in front)',
      child: Material(
        color: colors.creamBackground.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(ClosetteRadii.pill),
        elevation: 1,
        shadowColor: colors.warmShadow,
        child: InkWell(
          borderRadius: BorderRadius.circular(ClosetteRadii.pill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ClosetteSpacing.sm + 2,
              vertical: ClosetteSpacing.xs + 3,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.layers_rounded,
                  size: 15,
                  color: bottomOnTop ? colors.cobaltBlue : colors.inkBlack,
                ),
                const SizedBox(width: 4),
                Text(
                  bottomOnTop ? 'Bottom Front' : 'Top Front',
                  style: context.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                    color: bottomOnTop ? colors.cobaltBlue : colors.inkBlack,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StageIconButton extends StatelessWidget {
  const _StageIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.creamBackground.withValues(alpha: 0.92),
        shape: const CircleBorder(),
        elevation: 1,
        shadowColor: colors.warmShadow,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 18, color: colors.inkBlack),
          ),
        ),
      ),
    );
  }
}

class _GarmentCalloutPill extends StatelessWidget {
  const _GarmentCalloutPill({
    required this.label,
    required this.canCycle,
    required this.isLocked,
    required this.isSelected,
    required this.onTap,
    required this.onPrev,
    required this.onNext,
    required this.onToggleLock,
  });

  final String label;
  final bool canCycle;
  final bool isLocked;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToggleLock;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return Material(
      color: colors.creamBackground.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(ClosetteRadii.pill),
      elevation: 2,
      shadowColor: colors.warmShadow,
      child: InkWell(
        borderRadius: BorderRadius.circular(ClosetteRadii.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ClosetteRadii.pill),
            border: Border.all(
              color: isSelected ? colors.cobaltBlue : colors.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canCycle)
                InkWell(
                  borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                  onTap: onPrev,
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(Icons.chevron_left_rounded, size: 16),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  label,
                  style: context.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    color: colors.inkBlack,
                  ),
                ),
              ),
              if (canCycle)
                InkWell(
                  borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                  onTap: onNext,
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(Icons.chevron_right_rounded, size: 16),
                  ),
                ),
              InkWell(
                borderRadius: BorderRadius.circular(ClosetteRadii.pill),
                onTap: onToggleLock,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Icon(
                    isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                    size: 13,
                    color: isLocked ? colors.inkBlack : colors.softBrownMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Draws a clean, proportional fashion-studio mannequin silhouette scaled by
/// [mannequinSize].
class _MannequinPainter extends CustomPainter {
  const _MannequinPainter({
    required this.mannequinSize,
    required this.lineColor,
  });

  final MannequinSize mannequinSize;
  final Color lineColor;

  static const Color _mannequinColor = Color(0xFFE9EBEF);
  static const Color _mannequinShade = Color(0xFFD5D8DF);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final h = size.height;
    final unit = math.min(size.width * 0.45, h * 0.14);

    final wf = mannequinSize.widthFactor;
    final waistF = mannequinSize.waistFactor;
    final hipF = mannequinSize.hipFactor;
    final limbF = mannequinSize.limbFactor;

    final bodyPaint = Paint()..color = _mannequinColor;
    final shadePaint = Paint()..color = _mannequinShade;
    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    // Studio mannequin head (clean sculptural oval, no hair/face)
    final headCenter = Offset(cx, h * 0.11);
    final headRect = Rect.fromCenter(
      center: headCenter,
      width: unit * 0.78 * (0.94 + (wf - 1.0) * 0.25),
      height: unit * 0.98,
    );
    canvas.drawOval(headRect, bodyPaint);
    canvas.drawOval(headRect, strokePaint);

    // Neck
    final neckRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, h * 0.185),
        width: unit * 0.32 * (0.92 + (wf - 1.0) * 0.35),
        height: h * 0.06,
      ),
      Radius.circular(unit * 0.15),
    );
    canvas.drawRRect(neckRect, shadePaint);

    // Arms (positioned outside shoulder width, scaled by limbFactor)
    final shoulderX = unit * 0.86 * wf;
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + side * (shoulderX + unit * 0.08 * limbF), h * 0.23);
      canvas.rotate(side * -0.14);
      final armRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, h * 0.14),
          width: unit * 0.30 * limbF,
          height: h * 0.30,
        ),
        Radius.circular(unit * 0.16 * limbF),
      );
      canvas.drawRRect(armRect, bodyPaint);
      canvas.drawRRect(armRect, strokePaint);
      canvas.restore();
    }

    // Torso & Hips
    final waistX = unit * 0.58 * waistF;
    final hipX = unit * 0.74 * hipF;
    final torsoPath = Path()
      ..moveTo(cx - shoulderX, h * 0.22)
      ..quadraticBezierTo(cx, h * 0.20, cx + shoulderX, h * 0.22)
      ..quadraticBezierTo(
        cx + unit * 0.72 * ((wf + waistF) * 0.5),
        h * 0.36,
        cx + waistX,
        h * 0.42,
      )
      ..quadraticBezierTo(
        cx + unit * 0.82 * hipF,
        h * 0.49,
        cx + hipX,
        h * 0.56,
      )
      ..lineTo(cx - hipX, h * 0.56)
      ..quadraticBezierTo(
        cx - unit * 0.82 * hipF,
        h * 0.49,
        cx - waistX,
        h * 0.42,
      )
      ..quadraticBezierTo(
        cx - unit * 0.72 * ((wf + waistF) * 0.5),
        h * 0.36,
        cx - shoulderX,
        h * 0.22,
      )
      ..close();
    canvas.drawPath(torsoPath, bodyPaint);
    canvas.drawPath(torsoPath, strokePaint);

    // Subtle mannequin center seam & waist seam
    final seamPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(cx, h * 0.215),
      Offset(cx, h * 0.555),
      seamPaint,
    );
    canvas.drawLine(
      Offset(cx - waistX * 0.92, h * 0.42),
      Offset(cx + waistX * 0.92, h * 0.42),
      seamPaint,
    );

    // Legs
    final legWidth = unit * 0.44 * limbF;
    final legGap = unit * 0.12 * (0.9 + (hipF - 1.0) * 0.25);
    for (final side in [-1.0, 1.0]) {
      final legLeft = side < 0 ? cx - legGap - legWidth : cx + legGap;
      final legRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          legLeft,
          h * 0.54,
          legWidth,
          h * 0.38,
        ),
        Radius.circular(unit * 0.22 * limbF),
      );
      canvas.drawRRect(legRect, bodyPaint);
      canvas.drawRRect(legRect, strokePaint);

      // Mannequin base feet
      final shoeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          legLeft - unit * 0.03,
          h * 0.89,
          legWidth + unit * 0.06,
          h * 0.055,
        ),
        Radius.circular(unit * 0.18),
      );
      canvas.drawRRect(shoeRect, shadePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MannequinPainter oldDelegate) =>
      oldDelegate.mannequinSize != mannequinSize ||
      oldDelegate.lineColor != lineColor;
}
