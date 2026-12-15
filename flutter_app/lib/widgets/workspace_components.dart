import 'dart:ui';
import 'package:material_ui/material_ui.dart';

Color priorityColor(BuildContext context, String priority) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (priority) {
    'High' => Color(dark ? 0xFFFF9A9A : 0xFFB13C50),
    'Low' => Color(dark ? 0xFF93F0BC : 0xFF226547),
    _ => Color(dark ? 0xFFFFE39A : 0xFF85601C),
  };
}

/// Frosted surfaces use real backdrop blur only where it is useful.
/// Dense scrolling cards use a translucent gradient to limit GPU cost.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final double blur;
  final Color? tint;
  const GlassPanel(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(18),
      this.borderRadius = const BorderRadius.all(Radius.circular(24)),
      this.blur = 0,
      this.tint});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;
    final surface = tint ?? scheme.surface;
    final panel = DecoratedBox(
      decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                surface.withValues(alpha: dark ? .92 : .96),
                surface.withValues(alpha: dark ? .68 : .70)
              ]),
          border: Border.all(
              color: dark ? const Color(0x35D1F0D1) : const Color(0xAFFFFFFF))),
      child: Material(
          type: MaterialType.transparency,
          child: Padding(padding: padding, child: child)),
    );
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: borderRadius, boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: dark ? .17 : .055),
            blurRadius: 24,
            offset: const Offset(0, 9)),
      ]),
      child: ClipRRect(
          borderRadius: borderRadius,
          child: blur > 0
              ? BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                  child: panel)
              : panel),
    );
  }
}

class GlassScaffoldBackground extends StatelessWidget {
  final Widget child;
  const GlassScaffoldBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: dark
                      ? const [
                          Color(0xFF0A1410),
                          Color(0xFF14261B),
                          Color(0xFF0A120E)
                        ]
                      : const [
                          Color(0xFFF5F7EF),
                          Color(0xFFE5EFE1),
                          Color(0xFFF1F4EB)
                        ]))),
      IgnorePointer(
          child: DecoratedBox(
              decoration: BoxDecoration(
                  gradient: RadialGradient(
                      center: const Alignment(.65, -.9),
                      radius: 1.05,
                      colors: [
            Color(dark ? 0x80517B38 : 0x66C1DA91),
            Colors.transparent
          ])))),
      IgnorePointer(
          child: DecoratedBox(
              decoration: BoxDecoration(
                  gradient: RadialGradient(
                      center: const Alignment(-1, .7),
                      radius: .9,
                      colors: [
            Color(dark ? 0x55338B70 : 0x669ACDB6),
            Colors.transparent
          ])))),
      child,
    ]);
  }
}

class WorkspaceTag extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;
  const WorkspaceTag({super.key, required this.label, this.color, this.icon});
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = color ?? scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tint.withValues(alpha: .18)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: tint),
          const SizedBox(width: 5)
        ],
        Flexible(
            child: Text(label,
                style: TextStyle(
                    color: tint, fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class WorkspaceHeading extends StatelessWidget {
  final String title, subtitle, eyebrow;
  final Widget? action;
  const WorkspaceHeading(
      {super.key,
      required this.title,
      required this.subtitle,
      this.eyebrow = '',
      this.action});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (eyebrow.isNotEmpty) ...[
        Text(eyebrow,
            style: theme.textTheme.labelSmall?.copyWith(
                letterSpacing: 1.2,
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8)
      ],
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            child: Text(title,
                style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800, letterSpacing: -1))),
        if (action != null) action!,
      ]),
      const SizedBox(height: 8),
      Text(subtitle,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    ]);
  }
}
