import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/color_tokens.dart';
import '../theme/text_tokens.dart';
import '../theme/spacing.dart';

class CustomNumpad extends StatelessWidget {
  final ValueChanged<String> onKeyPressed;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final bool compact;

  const CustomNumpad({
    super.key,
    required this.onKeyPressed,
    required this.onBackspace,
    required this.onClear,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate key size based on width
        // 3 keys across with spacing
        final availableWidth = constraints.maxWidth;
        final keyWidth = (availableWidth - (SpacingTokens.p2 * 2)) / 3;
        final keyHeight = compact ? 52.0 : 60.0;
        final rowGap = compact ? 6.0 : SpacingTokens.p2;

        return Column(
          children: [
            _buildRow(['1', '2', '3'], keyWidth, keyHeight),
            SizedBox(height: rowGap),
            _buildRow(['4', '5', '6'], keyWidth, keyHeight),
            SizedBox(height: rowGap),
            _buildRow(['7', '8', '9'], keyWidth, keyHeight),
            SizedBox(height: rowGap),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildKey('.', keyWidth, keyHeight), // Decimal
                _buildKey('0', keyWidth, keyHeight),
                _buildKey(
                  '⌫',
                  keyWidth,
                  keyHeight,
                  isAction: true,
                ), // Backspace
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildRow(List<String> keys, double width, double height) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: keys.map((k) => _buildKey(k, width, height)).toList(),
    );
  }

  Widget _buildKey(
    String value,
    double width,
    double height, {
    bool isAction = false,
  }) {
    return _NumpadKey(
      label: value,
      width: width,
      height: height,
      isAction: isAction,
      onTap: () {
        HapticFeedback.lightImpact();
        if (value == '⌫') {
          onBackspace();
        } else {
          onKeyPressed(value);
        }
      },
    );
  }
}

class _NumpadKey extends StatefulWidget {
  final String label;
  final double width;
  final double height;
  final bool isAction;
  final VoidCallback onTap;

  const _NumpadKey({
    required this.label,
    required this.width,
    required this.height,
    required this.isAction,
    required this.onTap,
  });

  @override
  State<_NumpadKey> createState() => _NumpadKeyState();
}

class _NumpadKeyState extends State<_NumpadKey>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 60),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.92,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Styling based on prompt
    // Key background: #1A1F2C (layer 3)
    // Active key: #212738 (layer 4)
    // Font: Clash Display 22sp weight 600

    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AnalysisColors.layer3,
            borderRadius: BorderRadius.circular(SpacingTokens.r4),
            border: Border.all(color: AnalysisColors.borderDefault, width: 1),
          ),
          alignment: Alignment.center,
          child: widget.isAction
              ? Icon(
                  Icons.backspace_outlined,
                  color: AnalysisColors.textSecondary,
                )
              : Text(
                  widget.label,
                  style: TextTokens.displayFamily.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: AnalysisColors.textPrimary,
                  ),
                ),
        ),
      ),
    );
  }
}
