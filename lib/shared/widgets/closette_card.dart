import 'package:material_ui/material_ui.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';

/// Cozy café-styled card with soft-brown outline, large radius, and soft shadow.
class ClosetteCard extends StatelessWidget {
  const ClosetteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ClosetteSpacing.lg),
    this.backgroundColor,
    this.borderRadius = ClosetteRadii.lg,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final double borderRadius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.cardCream,
        borderRadius: radius,
        border: Border.all(color: colors.softBrown, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: colors.warmShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Banner-style café card (e.g. "Today's outfit", "Add new item") with
/// a subtle handwritten eyebrow label and decorative corner icon.
class ClosetteBannerCard extends StatelessWidget {
  const ClosetteBannerCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentBackground,
    this.trailing,
    this.onTap,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentBackground;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    return ClosetteCard(
      backgroundColor: accentBackground,
      borderRadius: ClosetteRadii.xl,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: colors.cardCream,
              borderRadius: BorderRadius.circular(ClosetteRadii.md),
              border: Border.all(color: colors.softBrown, width: 1.3),
            ),
            child: Icon(icon, color: colors.cherryRed, size: 28),
          ),
          const SizedBox(width: ClosetteSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: ClosetteTheme.handwrittenStyle(
                    context,
                    fontSize: 17,
                    color: colors.deepBlue,
                  ),
                ),
                Text(
                  title,
                  style: context.textTheme.titleLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: context.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: ClosetteSpacing.sm),
            trailing!,
          ] else
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: colors.softBrown,
            ),
        ],
      ),
    );
  }
}
