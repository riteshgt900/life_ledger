import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/components/glass_card.dart';

class CustomThemeScreen extends StatefulWidget {
  const CustomThemeScreen({super.key});

  @override
  State<CustomThemeScreen> createState() => _CustomThemeScreenState();
}

class _CustomThemeScreenState extends State<CustomThemeScreen> {
  late Color _bgColor;
  late Color _cardColor;
  late Color _primaryColor;
  late Color _secondaryColor;

  @override
  void initState() {
    super.initState();
    _bgColor = AnalysisColors.layer0;
    _cardColor = AnalysisColors.layer2;
    _primaryColor = AnalysisColors.accentPrimary;
    _secondaryColor = AnalysisColors.accentSecondary;
  }

  void _openColorPicker(String title, Color currentColor, ValueChanged<Color> onColorChanged) {
    Color tempColor = currentColor;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          alignment: Alignment.topCenter,
          backgroundColor: AnalysisColors.layer3,
          title: Text(title, style: TextTokens.textTheme.titleMedium),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: tempColor,
              onColorChanged: (color) {
                tempColor = color;
              },
              enableAlpha: false,
              displayThumbColor: true,
              pickerAreaHeightPercent: 0.8,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('Apply', style: TextStyle(color: AnalysisColors.accentPrimary)),
              onPressed: () {
                onColorChanged(tempColor);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _saveAndApplyTheme(AppState appState) async {
    final customThemeMap = {
      'layer0': _bgColor.value,
      'layer2': _cardColor.value,
      'accentPrimary': _primaryColor.value,
      'accentSecondary': _secondaryColor.value,
    };
    
    await appState.setThemePreset('custom', customThemeMap);
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Custom Theme Applied!', style: TextStyle(color: AnalysisColors.textPrimary)),
        backgroundColor: AnalysisColors.layer3,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        return Scaffold(
          backgroundColor: AnalysisColors.layer0,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text('Custom Theme', style: TextTokens.textTheme.headlineMedium),
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(SpacingTokens.p4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BUILD YOUR RECIPE', style: TextTokens.textTheme.labelSmall),
                SizedBox(height: SpacingTokens.p4),
                
                _buildColorSelector(
                  title: 'Base Background',
                  subtitle: 'The deepest layer of the app.',
                  color: _bgColor,
                  onTap: () => _openColorPicker('Base Background', _bgColor, (c) => setState(() => _bgColor = c)),
                ),
                SizedBox(height: SpacingTokens.p3),

                _buildColorSelector(
                  title: 'Surface Cards',
                  subtitle: 'The background for floating widgets and lists.',
                  color: _cardColor,
                  onTap: () => _openColorPicker('Surface Cards', _cardColor, (c) => setState(() => _cardColor = c)),
                ),
                SizedBox(height: SpacingTokens.p3),

                _buildColorSelector(
                  title: 'Primary Accent',
                  subtitle: 'Buttons, borders, and main interactions.',
                  color: _primaryColor,
                  onTap: () => _openColorPicker('Primary Accent', _primaryColor, (c) => setState(() => _primaryColor = c)),
                ),
                SizedBox(height: SpacingTokens.p3),

                _buildColorSelector(
                  title: 'Secondary Accent',
                  subtitle: 'Gradients, charts, and secondary callouts.',
                  color: _secondaryColor,
                  onTap: () => _openColorPicker('Secondary Accent', _secondaryColor, (c) => setState(() => _secondaryColor = c)),
                ),
                SizedBox(height: SpacingTokens.p6),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () => _saveAndApplyTheme(appState),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(SpacingTokens.r3)),
                    ),
                    child: Text(
                      'Apply Custom Theme',
                      style: TextTokens.textTheme.titleMedium?.copyWith(
                        color: _primaryColor.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildColorSelector({
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        child: Padding(
          padding: const EdgeInsets.all(SpacingTokens.p4),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: AnalysisColors.borderDefault, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
              SizedBox(width: SpacingTokens.p4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextTokens.textTheme.titleMedium),
                    SizedBox(height: 4),
                    Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.colorize, color: AnalysisColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
