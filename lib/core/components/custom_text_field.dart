import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import '../theme/color_tokens.dart';
import '../theme/text_tokens.dart';
import '../theme/spacing.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final IconData? prefixIcon;
  final bool obscureText;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const CustomTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.obscureText = false,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextTokens.textTheme.labelSmall?.copyWith(
            color: AnalysisColors.textSecondary,
          ),
        ),
        SizedBox(height: SpacingTokens.p2),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: TextTokens.textTheme.bodyLarge,
          cursorColor: AnalysisColors.accentPrimary,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon != null 
                ? Icon(prefixIcon, color: AnalysisColors.textSecondary, size: 20) 
                : null,
            errorText: errorText,
          ),
        ),
      ],
    );
  }
}
