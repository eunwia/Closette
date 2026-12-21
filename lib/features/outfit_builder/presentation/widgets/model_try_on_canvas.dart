import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/constants.dart';
import '../../../../core/theme.dart';
import '../../../../core/utils/image_helper.dart' hide Rect;
import '../../../../data/models/clothing_item_model.dart';

/// Built-in offline mannequin / avatar presets for the 2D Try-On canvas.
enum ModelPreset {
  studio('Studio', Color(0xFFE9EBEF), Color(0xFFD5D8DF), Color(0xFF9AA0AB)),
  ivory('Mei', Color(0xFFF6DDD0), Color(0xFFEBC3B2), Color(0xFF3A2D2B)),
  warmTan('Sora', Color(0xFFE0B48D), Color(0xFFC9976E), Color(0xFF2E221E)),
  espresso('Zara', Color(0xFF9B6B4F), Color(0xFF7D5037), Color(0xFF1F1715));

  const ModelPreset(
    this.label,
    this.skinColor,
    this.shadeColor,
    this.hairColor,
  );

  final String label;
  final Color skinColor;
  final Color shadeColor;
  final Color hairColor;
}

/// Interactive 100% offline 2D mannequin / paper-doll try-on canvas.
///
/// Layers the selected [bottomItem] and [topItem] over either a stylized
/// [ModelPreset] silhouette or a user-selected local full-body photo.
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
  ModelPreset _preset = ModelPreset.ivory;
  String? _customPhotoPath;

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

  Future<void> _pickCustomModelPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1440,
      );
      if (picked == null) return;
      final savedPath = await ImageHelper.processAndSaveImage(
        sourcePath: picked.path,
        removeBackground: false,
      );
      if (!mounted) return;
      setState(() {
        _customPhotoPath = savedPath;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load model photo: $e')),
      );
    }
  }

  void _openModelPicker() {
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
                  'Choose Model',
                  style: ctx.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClosetteSpacing.xs),
                Text(
                  '100% offline • Tap a preset or use your own photo',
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
                  children: ModelPreset.values.map((preset) {
                    final selected =
                        _customPhotoPath == null && _preset == preset;
                    return ChoiceChip(
                      avatar: CircleAvatar(
                        backgroundColor: preset.skinColor,
                        radius: 10,
                      ),
                      label: Text(preset.label),
                      selected: selected,
                      onSelected: (_) {
                        setState(() {
                          _preset = preset;
                          _customPhotoPath = null;
                        });
                        Navigator.of(ctx).pop();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: ClosetteSpacing.lg),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _pickCustomModelPhoto();
                  },
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Use My Own Photo'),
                ),
                if (_customPhotoPath != null) ...[
                  const SizedBox(height: ClosetteSpacing.sm),
                  TextButton(
                    onPressed: () {
                      setState(() => _customPhotoPath = null);
                      Navigator.of(ctx).pop();
                    },
                    child: const Text('Switch Back to Mannequin'),
                  ),
                ],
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

                          // Base model (custom photo or stylized mannequin)
                          if (_customPhotoPath != null &&
                              File(_customPhotoPath!).existsSync())
                            Positioned.fill(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: width * 0.14,
                                  vertical: height * 0.05,
                                ),
                                child: ClipRRect(
                                  borderRadius:
                                      BorderRadius.circular(ClosetteRadii.lg),
                                  child: Image.file(
                                    File(_customPhotoPath!),
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            )
                          else
                            Positioned.fill(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: height * 0.06,
                                ),
                                child: CustomPaint(
                                  painter: _MannequinPainter(
                                    preset: _preset,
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
                                baseWidth: width * 0.42,
                                baseHeight: height * 0.28,
                                offset: _topOffset,
                                scale: _topScale,
                              ),
                            if (widget.bottomItem != null)
                              _buildDraggableGarment(
                                item: widget.bottomItem!,
                                category: ClothingCategory.bottom,
                                baseTop: height * 0.43,
                                baseWidth: width * 0.40,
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
                                baseWidth: width * 0.40,
                                baseHeight: height * 0.36,
                                offset: _bottomOffset,
                                scale: _bottomScale,
                              ),
                            if (widget.topItem != null)
                              _buildDraggableGarment(
                                item: widget.topItem!,
                                category: ClothingCategory.top,
                                baseTop: height * 0.22,
                                baseWidth: width * 0.42,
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

                // Top-left: Model avatar selector + Layer order toggle
                Positioned(
                  top: ClosetteSpacing.md,
                  left: ClosetteSpacing.md,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ModelChip(
                        label: _customPhotoPath != null
                            ? 'My Photo'
                            : _preset.label,
                        swatchColor: _preset.skinColor,
                        isCustomPhoto: _customPhotoPath != null,
                        onTap: _openModelPicker,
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

class _ModelChip extends StatelessWidget {
  const _ModelChip({
    required this.label,
    required this.swatchColor,
    required this.isCustomPhoto,
    required this.onTap,
  });

  final String label;
  final Color swatchColor;
  final bool isCustomPhoto;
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
              CircleAvatar(
                radius: 10,
                backgroundColor: swatchColor,
                child: isCustomPhoto
                    ? Icon(Icons.person_rounded, size: 12, color: colors.inkBlack)
                    : null,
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

/// Draws a clean, proportional fashion-studio mannequin silhouette.
class _MannequinPainter extends CustomPainter {
  const _MannequinPainter({
    required this.preset,
    required this.lineColor,
  });

  final ModelPreset preset;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final h = size.height;
    final unit = math.min(size.width * 0.45, h * 0.14);

    final bodyPaint = Paint()..color = preset.skinColor;
    final shadePaint = Paint()..color = preset.shadeColor;
    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    // Hair back (if not studio mannequin)
    if (preset != ModelPreset.studio) {
      final hairPaint = Paint()..color = preset.hairColor;
      canvas.drawCircle(Offset(cx, h * 0.105), unit * 0.54, hairPaint);
      // Twin buns / cute silhouette
      canvas.drawCircle(
        Offset(cx - unit * 0.48, h * 0.085),
        unit * 0.22,
        hairPaint,
      );
      canvas.drawCircle(
        Offset(cx + unit * 0.48, h * 0.085),
        unit * 0.22,
        hairPaint,
      );
    }

    // Head
    final headCenter = Offset(cx, h * 0.11);
    canvas.drawOval(
      Rect.fromCenter(
        center: headCenter,
        width: unit * 0.86,
        height: unit * 1.04,
      ),
      bodyPaint,
    );

    // Subtle facial features for character presets
    if (preset != ModelPreset.studio) {
      final featurePaint = Paint()
        ..color = preset.hairColor.withValues(alpha: 0.75);
      canvas.drawCircle(
        Offset(cx - unit * 0.16, h * 0.112),
        unit * 0.045,
        featurePaint,
      );
      canvas.drawCircle(
        Offset(cx + unit * 0.16, h * 0.112),
        unit * 0.045,
        featurePaint,
      );
    }

    // Neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.185),
          width: unit * 0.34,
          height: h * 0.06,
        ),
        Radius.circular(unit * 0.15),
      ),
      shadePaint,
    );

    // Arms (slightly angled outward for natural garment layering)
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + side * unit * 0.92, h * 0.23);
      canvas.rotate(side * -0.14);
      final armRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, h * 0.14),
          width: unit * 0.32,
          height: h * 0.30,
        ),
        Radius.circular(unit * 0.16),
      );
      canvas.drawRRect(armRect, bodyPaint);
      canvas.drawRRect(armRect, strokePaint);
      canvas.restore();
    }

    // Torso & Hips
    final torsoPath = Path()
      ..moveTo(cx - unit * 0.86, h * 0.22)
      ..quadraticBezierTo(cx, h * 0.20, cx + unit * 0.86, h * 0.22)
      ..quadraticBezierTo(
        cx + unit * 0.72,
        h * 0.36,
        cx + unit * 0.58,
        h * 0.42,
      )
      ..quadraticBezierTo(
        cx + unit * 0.82,
        h * 0.49,
        cx + unit * 0.74,
        h * 0.56,
      )
      ..lineTo(cx - unit * 0.74, h * 0.56)
      ..quadraticBezierTo(
        cx - unit * 0.82,
        h * 0.49,
        cx - unit * 0.58,
        h * 0.42,
      )
      ..quadraticBezierTo(
        cx - unit * 0.72,
        h * 0.36,
        cx - unit * 0.86,
        h * 0.22,
      )
      ..close();
    canvas.drawPath(torsoPath, bodyPaint);
    canvas.drawPath(torsoPath, strokePaint);

    // Legs
    for (final side in [-1.0, 1.0]) {
      final legRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          cx + (side < 0 ? -unit * 0.58 : unit * 0.12),
          h * 0.54,
          unit * 0.46,
          h * 0.38,
        ),
        Radius.circular(unit * 0.22),
      );
      canvas.drawRRect(legRect, bodyPaint);
      canvas.drawRRect(legRect, strokePaint);

      // Simple shoes/feet
      final shoeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          cx + (side < 0 ? -unit * 0.62 : unit * 0.10),
          h * 0.89,
          unit * 0.52,
          h * 0.055,
        ),
        Radius.circular(unit * 0.18),
      );
      canvas.drawRRect(shoeRect, shadePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MannequinPainter oldDelegate) =>
      oldDelegate.preset != preset || oldDelegate.lineColor != lineColor;
}
