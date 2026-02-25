import 'package:flutter/material.dart';
import '../theme/color_tokens.dart';

/// Global top-positioned toast utility.
/// Replaces all SnackBar usage to avoid blocking the bottom navigation bar.
class AppToast {
  static OverlayEntry? _currentEntry;

  /// Show a toast at the top of the screen.
  /// [type] controls icon/color: 'success', 'error', 'info', 'warning'
  static void show(
    BuildContext context,
    String message, {
    String type = 'success',
    Duration duration = const Duration(seconds: 3),
  }) {
    // Dismiss any existing toast
    _currentEntry?.remove();
    _currentEntry = null;

    final Color bgColor;
    final Color iconColor;
    final IconData icon;

    switch (type) {
      case 'error':
        bgColor = AnalysisColors.expense.withValues(alpha: 0.15);
        iconColor = AnalysisColors.expense;
        icon = Icons.error_outline_rounded;
        break;
      case 'warning':
        bgColor = AnalysisColors.accentTertiary.withValues(alpha: 0.15);
        iconColor = AnalysisColors.accentTertiary;
        icon = Icons.warning_amber_rounded;
        break;
      case 'info':
        bgColor = AnalysisColors.accentPrimary.withValues(alpha: 0.15);
        iconColor = AnalysisColors.accentPrimary;
        icon = Icons.info_outline_rounded;
        break;
      case 'success':
      default:
        bgColor = AnalysisColors.income.withValues(alpha: 0.15);
        iconColor = AnalysisColors.income;
        icon = Icons.check_circle_outline_rounded;
        break;
    }

    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (ctx) => _ToastWidget(
        message: message,
        bgColor: bgColor,
        iconColor: iconColor,
        icon: icon,
        duration: duration,
        onDismiss: () {
          _currentEntry?.remove();
          _currentEntry = null;
        },
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);

    // Auto-remove after duration
    Future.delayed(duration + const Duration(milliseconds: 300), () {
      if (_currentEntry == entry) {
        _currentEntry?.remove();
        _currentEntry = null;
      }
    });
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final Color bgColor;
  final Color iconColor;
  final IconData icon;
  final Duration duration;
  final VoidCallback onDismiss;

  const _ToastWidget({
    required this.message,
    required this.bgColor,
    required this.iconColor,
    required this.icon,
    required this.duration,
    required this.onDismiss,
  });

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, -1.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();

    // Schedule fade-out
    Future.delayed(widget.duration, () {
      if (mounted) _ctrl.reverse().then((_) => widget.onDismiss());
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Positioned(
      top: topPadding + 8,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _opacity,
          child: GestureDetector(
            onTap: () => _ctrl.reverse().then((_) => widget.onDismiss()),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AnalysisColors.layer2,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: widget.iconColor.withValues(alpha: 0.4), width: 1),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 6)),
                    BoxShadow(color: widget.iconColor.withValues(alpha: 0.1), blurRadius: 12),
                  ],
                ),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: widget.bgColor, shape: BoxShape.circle),
                    child: Icon(widget.icon, color: widget.iconColor, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(
                    widget.message,
                    style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 13.5, height: 1.4),
                  )),
                  Icon(Icons.close_rounded, color: AnalysisColors.textTertiary, size: 16),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
