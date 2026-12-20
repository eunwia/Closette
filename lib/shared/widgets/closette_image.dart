import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';

/// Displays a clothing item image from disk with graceful fallback.
class ClosetteImage extends StatelessWidget {
  const ClosetteImage({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.borderRadius = ClosetteRadii.md,
    this.placeholderIcon = Icons.checkroom_rounded,
  });

  final String? imagePath;
  final BoxFit fit;
  final double borderRadius;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final path = imagePath;

    Widget content;
    if (path == null || path.isEmpty || !File(path).existsSync()) {
      content = Container(
        color: colors.butterTint.withValues(alpha: 0.45),
        child: Center(
          child: Icon(
            placeholderIcon,
            size: 36,
            color: colors.softBrownMuted,
          ),
        ),
      );
    } else {
      content = Image.file(
        File(path),
        fit: fit,
        errorBuilder: (_, _, _) => Container(
          color: colors.blushTint.withValues(alpha: 0.5),
          child: Center(
            child: Icon(
              Icons.broken_image_rounded,
              size: 32,
              color: colors.softBrownMuted,
            ),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: content,
    );
  }
}
