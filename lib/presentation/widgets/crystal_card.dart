import 'package:flutter/material.dart';
import '../../core/theme/crystal_shadows.dart';

class CrystalCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final bool hasShadow;

  const CrystalCard({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.color,
    this.hasShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: hasShadow ? CrystalShadows.low() : null,
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant, // Ghost Border from theme
          width: 1.0, 
        ),
      ),
      child: Padding(
        padding: padding!,
        child: child,
      ),
    );
  }
}
