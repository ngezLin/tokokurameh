import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Semantic tone matching Kite UI
enum KiteTone { neutral, success, warning, danger, info }

class KiteRadius {
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
  static const BorderRadius allSm = BorderRadius.all(Radius.circular(8));
  static const BorderRadius allLg = BorderRadius.all(Radius.circular(16));
}

class KiteSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}

/// Kite-style Pill Badge for status indicators
class KiteBadge extends StatelessWidget {
  const KiteBadge(
    this.label, {
    super.key,
    this.tone = KiteTone.neutral,
    this.icon,
  });

  final String label;
  final KiteTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      KiteTone.neutral => (const Color(0xFFF1F5F9), const Color(0xFF475569)),
      KiteTone.success => (AppTheme.successBg, AppTheme.success),
      KiteTone.warning => (AppTheme.warningBg, AppTheme.warning),
      KiteTone.danger => (AppTheme.dangerBg, AppTheme.danger),
      KiteTone.info => (AppTheme.infoBg, AppTheme.info),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: KiteRadius.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kite-style Bordered Card with optional header, icon, and actions
class KiteCard extends StatelessWidget {
  const KiteCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.padding,
    this.onTap,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      padding: padding ?? const EdgeInsets.all(KiteSpace.lg),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        border: Border.all(color: AppTheme.softBorderColor),
        borderRadius: KiteRadius.allLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: KiteSpace.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.charcoalText,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.mutedText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: KiteSpace.md),
          ],
          child,
        ],
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: KiteRadius.allLg,
          child: content,
        ),
      );
    }

    return content;
  }
}

/// Kite-style Stat Tile with primary metric, label, and trend/delta tone
class KiteStatTile extends StatelessWidget {
  const KiteStatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.delta,
    this.deltaTone = KiteTone.neutral,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final String? delta;
  final KiteTone deltaTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return KiteCard(
      onTap: onTap,
      padding: const EdgeInsets.all(KiteSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.mutedText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (icon != null)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryLight,
                    borderRadius: KiteRadius.allSm,
                  ),
                  child: Icon(icon, size: 16, color: AppTheme.primaryColor),
                ),
            ],
          ),
          const SizedBox(height: KiteSpace.sm),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: AppTheme.charcoalText,
            ),
          ),
          if (delta != null) ...[
            const SizedBox(height: KiteSpace.xs),
            KiteBadge(delta!, tone: deltaTone),
          ],
        ],
      ),
    );
  }
}
