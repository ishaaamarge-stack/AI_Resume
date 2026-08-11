import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class AppPage extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const AppPage(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.fromLTRB(22, 18, 22, 120)});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Padding(padding: padding, child: child))),
      );
}

class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  const SoftCard(
      {super.key,
      required this.child,
      this.onTap,
      this.color,
      this.padding = const EdgeInsets.all(20)});
  @override
  Widget build(BuildContext context) => _Pressable(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                  color: const Color(0xFF3B246B).withValues(alpha: .07),
                  blurRadius: 28,
                  offset: const Offset(0, 12))
            ],
          ),
          child: child,
        ),
      );
}

class _Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _Pressable({required this.child, this.onTap});
  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: widget.onTap,
        onTapDown:
            widget.onTap == null ? null : (_) => setState(() => down = true),
        onTapCancel:
            widget.onTap == null ? null : () => setState(() => down = false),
        onTapUp:
            widget.onTap == null ? null : (_) => setState(() => down = false),
        child: AnimatedScale(
            scale: down ? .975 : 1,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: widget.child),
      );
}

class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool light;
  const GradientButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.icon,
      this.light = false});
  @override
  Widget build(BuildContext context) => _Pressable(
        onTap: onPressed,
        child: AnimatedOpacity(
          opacity: onPressed == null ? .55 : 1,
          duration: const Duration(milliseconds: 180),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 17),
            decoration: BoxDecoration(
              gradient: light ? null : AppTheme.gradient,
              color: light ? Colors.white : null,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                    color: AppTheme.primary.withValues(alpha: .22),
                    blurRadius: 22,
                    offset: const Offset(0, 10))
              ],
            ),
            child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon,
                        size: 20,
                        color: light ? AppTheme.primary : Colors.white),
                    const SizedBox(width: 10)
                  ],
                  Flexible(
                      child: Text(label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: light ? AppTheme.primary : Colors.white,
                              fontWeight: FontWeight.w700))),
                ]),
          ),
        ),
      );
}

class ScoreRing extends StatelessWidget {
  final int score;
  final double size;
  final bool animate;
  final String? caption;
  const ScoreRing(
      {super.key,
      required this.score,
      this.size = 72,
      this.animate = true,
      this.caption});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: score / 100),
        duration: animate ? const Duration(milliseconds: 1200) : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (_, value, __) => SizedBox.square(
            dimension: size,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox.square(
                  dimension: size,
                  child: CircularProgressIndicator(
                      value: value,
                      strokeWidth: size * .085,
                      strokeCap: StrokeCap.round,
                      backgroundColor: AppTheme.primary.withValues(alpha: .1),
                      valueColor:
                          const AlwaysStoppedAnimation(AppTheme.primary))),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${(value * 100).round()}',
                    style: TextStyle(
                        fontSize: size * .27,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface)),
                if (caption != null)
                  Text(caption!,
                      style: TextStyle(
                          fontSize: size * .11, color: AppTheme.muted))
              ]),
            ])),
      );
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHeading(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!))
      ]);
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, message;
  final Widget? action;
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.message,
      this.action});
  @override
  Widget build(BuildContext context) => Center(
      child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 52, color: AppTheme.primary),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 20), action!]
          ])));
}

class SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final bool expanded;
  const SectionCard(
      {super.key,
      required this.title,
      required this.icon,
      required this.child,
      this.expanded = false});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SoftCard(
          padding: EdgeInsets.zero,
          child: ExpansionTile(
              initiallyExpanded: expanded,
              tilePadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
              childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              leading: Icon(icon, color: AppTheme.primary),
              title: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              children: [
                Align(alignment: Alignment.centerLeft, child: child)
              ])));
}

class BulletList extends StatelessWidget {
  final List<String> items;
  const BulletList(this.items, {super.key});
  @override
  Widget build(BuildContext context) => items.isEmpty
      ? const Text('No issues detected.')
      : Column(
          children: items
              .map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            margin: const EdgeInsets.only(top: 7),
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle)),
                        const SizedBox(width: 11),
                        Expanded(child: Text(e))
                      ])))
              .toList());
}

String label(String value) => value
    .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(1)}')
    .replaceFirstMapped(RegExp(r'^.'), (m) => m.group(0)!.toUpperCase());
