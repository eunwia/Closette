import 'package:material_ui/material_ui.dart';
import '../../core/constants.dart';
import '../../core/theme.dart';

/// Clean borderless iOS bento-style card with subtle elevation.
class ClosetteCard extends StatelessWidget {
  const ClosetteCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ClosetteSpacing.lg),
    this.backgroundColor,
    this.borderRadius = ClosetteRadii.lg,
    this.onTap,
    this.onLongPress,
    this.showShadow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final double borderRadius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.cardCream,
        borderRadius: radius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: colors.warmShadow,
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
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

/// Crisp iOS widget-style banner card.
class ClosetteBannerCard extends StatelessWidget {
  const ClosetteBannerCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentBackground,
    this.foregroundColor,
    this.trailing,
    this.onTap,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentBackground;
  final Color? foregroundColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.closetteColors;
    final fg = foregroundColor ?? colors.inkBlack;

    return ClosetteCard(
      backgroundColor: accentBackground,
      borderRadius: ClosetteRadii.xl,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.creamBackground.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(ClosetteRadii.md),
            ),
            child: Icon(icon, color: colors.inkBlack, size: 24),
          ),
          const SizedBox(width: ClosetteSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: ClosetteTheme.eyebrowStyle(
                    context,
                    fontSize: 12,
                    color: fg.withValues(alpha: 0.72),
                  ),
                ),
                Text(
                  title,
                  style: context.textTheme.titleLarge?.copyWith(color: fg),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: fg.withValues(alpha: 0.78),
                  ),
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
              color: fg.withValues(alpha: 0.7),
            ),
        ],
      ),
    );
  }
}
