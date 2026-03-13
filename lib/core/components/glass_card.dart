import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import '../theme/color_tokens.dart';
import '../theme/spacing.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final VoidCallback? onTap;
  final LinearGradient? gradient;
  final Color? backgroundColor;
  final bool hasBorder;
  final BoxBorder? border;
  final bool enableShimmer;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.onTap,
    this.gradient,
    this.backgroundColor,
    this.hasBorder = true,
    this.border,
    this.enableShimmer = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin ?? EdgeInsets.zero,
      decoration: BoxDecoration(
        color: backgroundColor ?? AnalysisColors.layer2,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius ?? SpacingTokens.r5),
        border: border ?? (hasBorder 
            ? Border.all(color: AnalysisColors.borderDefault, width: 1)
            : null),
        boxShadow: [
          BoxShadow(
            color: AnalysisColors.layer0.withOpacity(0.2),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius ?? SpacingTokens.r5),
          child: Padding(
            padding: padding ?? EdgeInsets.all(SpacingTokens.p4),
            child: child,
          ),
        ),
      ),
    );

    if (enableShimmer) {
      return card
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(
            delay: 2.seconds,
            duration: 1500.ms,
            color: Colors.white.withOpacity(0.05),
          );
    }

    return card;
  }
}
