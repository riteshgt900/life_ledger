import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/color_tokens.dart';
import '../theme/spacing.dart';
import '../theme/text_tokens.dart';
import '../utils/haptic_system.dart';

enum ButtonVariant { primary, secondary, ghost, destructive }

class PremiumButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final ButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;

  const PremiumButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = ButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
  });

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap != null && !widget.isLoading) {
      _controller.forward();
      if (widget.variant == ButtonVariant.destructive) {
        HapticSystem.heavyDelete();
      } else if (widget.variant == ButtonVariant.primary) {
        HapticSystem.mediumConfirm();
      } else {
        HapticSystem.lightTap();
      }
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onTap != null && !widget.isLoading) {
      _controller.reverse();
      widget.onTap!();
    }
  }

  void _handleTapCancel() {
    if (widget.onTap != null && !widget.isLoading) {
      _controller.reverse();
    }
  }

  Color _getBackgroundColor() {
    if (widget.onTap == null) return AnalysisColors.layer4; // Disabled
    switch (widget.variant) {
      case ButtonVariant.primary:
        return AnalysisColors.accentPrimary;
      case ButtonVariant.secondary:
        return AnalysisColors.layer3; // Surface elevated
      case ButtonVariant.destructive:
        return AnalysisColors.expense.withOpacity(0.15);
      case ButtonVariant.ghost:
        return Colors.transparent;
    }
  }

  Color _getTextColor() {
    if (widget.onTap == null) return AnalysisColors.textDisabled;
    switch (widget.variant) {
      case ButtonVariant.primary:
        return AnalysisColors.textInverse;
      case ButtonVariant.secondary:
        return AnalysisColors.textPrimary;
      case ButtonVariant.destructive:
        return AnalysisColors.expense;
      case ButtonVariant.ghost:
        return AnalysisColors.accentPrimary;
    }
  }

  Border? _getBorder() {
    if (widget.variant == ButtonVariant.secondary) {
      return Border.all(color: AnalysisColors.borderDefault);
    }
    if (widget.variant == ButtonVariant.destructive) {
      return Border.all(color: AnalysisColors.expense.withOpacity(0.5));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.isFullWidth ? double.infinity : null,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _getBackgroundColor(),
            borderRadius: BorderRadius.circular(SpacingTokens.r4),
            border: _getBorder(),
            boxShadow: widget.variant == ButtonVariant.primary && widget.onTap != null
                ? [
                    BoxShadow(
                      color: AnalysisColors.accentPrimary.withOpacity(0.3),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    )
                  ]
                : null,
          ),
          child: widget.isLoading
              ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(_getTextColor()),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 20, color: _getTextColor()),
                      SizedBox(width: SpacingTokens.p2),
                    ],
                    Text(
                      widget.label,
                      style: TextTokens.textTheme.labelLarge?.copyWith(
                        color: _getTextColor(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
