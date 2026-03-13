import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/color_tokens.dart';

/// A premium, animated checkmark that "draws" itself.
/// Used for providing immediate visual confirmation of successful actions.
class SuccessCheckmark extends StatelessWidget {
  final double size;
  final Color? color;

  const SuccessCheckmark({
    super.key,
    this.size = 64.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = color ?? AnalysisColors.accentSecondary;

    return Center(
      child: Animate(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            color: primaryColor,
            size: size * 0.6,
          ),
        ),
      ).scale(
        duration: 400.ms,
        curve: Curves.elasticOut,
      ).rotate(
        begin: -0.2,
        end: 0,
        duration: 500.ms,
        curve: Curves.elasticOut,
      ).then().shimmer(
        duration: 800.ms,
        color: Colors.white.withOpacity(0.3),
      ),
    );
  }
}
