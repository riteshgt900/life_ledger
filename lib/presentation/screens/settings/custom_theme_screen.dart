import 'package:flutter/material.dart';
import 'package:life_ledger/core/utils/app_toast.dart';
import 'package:flutter/services.dart';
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
  late Color _incomeColor;
  late Color _expenseColor;

  @override
  void initState() {
    super.initState();
    _bgColor       = AnalysisColors.layer0;
    _cardColor     = AnalysisColors.layer2;
    _primaryColor  = AnalysisColors.accentPrimary;
    _secondaryColor = AnalysisColors.accentSecondary;
    _incomeColor   = AnalysisColors.income;
    _expenseColor  = AnalysisColors.expense;
  }

  void _openColorPicker(String title, Color current, ValueChanged<Color> onChanged) {
    Color temp = current;
    final hexCtrl = TextEditingController(text: _colorToHex(current));
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => AlertDialog(
      backgroundColor: AnalysisColors.layer3,
      title: Text(title, style: TextTokens.textTheme.titleMedium),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Hex input row
        Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: temp, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white24))),
          const SizedBox(width: 10),
          Expanded(child: TextField(
            controller: hexCtrl,
            style: TextStyle(color: AnalysisColors.textPrimary, fontFamily: 'monospace'),
            decoration: InputDecoration(
              prefixText: '#', prefixStyle: TextStyle(color: AnalysisColors.textSecondary),
              hintText: 'RRGGBB', hintStyle: TextStyle(color: AnalysisColors.textTertiary),
              isDense: true, filled: true, fillColor: AnalysisColors.layer4,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            ),
            maxLength: 6,
            buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f]'))],
            onChanged: (val) {
              if (val.length == 6) {
                try {
                  final parsed = Color(int.parse('FF$val', radix: 16));
                  ss(() { temp = parsed; hexCtrl.text = val; });
                } catch (_) {}
              }
            },
          )),
        ]),
        const SizedBox(height: 16),
        ColorPicker(
          pickerColor: temp,
          onColorChanged: (c) {
            ss(() { temp = c; hexCtrl.text = _colorToHex(c); });
          },
          enableAlpha: false, displayThumbColor: true, pickerAreaHeightPercent: 0.75,
        ),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: temp),
          onPressed: () { onChanged(temp); Navigator.pop(ctx); },
          child: Text('Apply', style: TextStyle(color: temp.computeLuminance() > 0.5 ? Colors.black : Colors.white)),
        ),
      ],
    )));
  }

  String _colorToHex(Color c) {
    final argb = c.value;
    return argb.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase();
  }

  void _resetToCurrentTheme() {
    setState(() {
      _bgColor = AnalysisColors.layer0;
      _cardColor = AnalysisColors.layer2;
      _primaryColor = AnalysisColors.accentPrimary;
      _secondaryColor = AnalysisColors.accentSecondary;
      _incomeColor = AnalysisColors.income;
      _expenseColor = AnalysisColors.expense;
    });
  }

  void _saveAndApply(AppState appState) async {
    final map = {
      'layer0': _bgColor.value,
      'layer2': _cardColor.value,
      'accentPrimary': _primaryColor.value,
      'accentSecondary': _secondaryColor.value,
    };
    // Also apply income/expense which aren't in the 4-color map; patch manually
    AnalysisColors.income = _incomeColor;
    AnalysisColors.expense = _expenseColor;
    AnalysisColors.expenseDim = Color.lerp(_expenseColor, Colors.black, 0.2)!;

    await appState.setThemePreset('custom', map);
    if (!mounted) return;
    AppToast.show(context, 'Custom Theme Applied!');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(builder: (context, appState, _) => Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        title: Text('Custom Recipe', style: TextTokens.textTheme.headlineMedium),
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
        actions: [
          TextButton.icon(
            icon: Icon(Icons.refresh_rounded, color: AnalysisColors.textSecondary, size: 16),
            label: Text('Reset', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13)),
            onPressed: _resetToCurrentTheme,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Live Preview Panel
          _LivePreviewCard(bg: _bgColor, card: _cardColor, primary: _primaryColor, secondary: _secondaryColor, income: _incomeColor, expense: _expenseColor),
          const SizedBox(height: SpacingTokens.p5),

          // Color controls label
          Row(children: [
            Icon(Icons.colorize, color: AnalysisColors.textTertiary, size: 16),
            const SizedBox(width: 6),
            Text('COLOR CONTROLS', style: TextTokens.textTheme.labelSmall?.copyWith(letterSpacing: 1.5, color: AnalysisColors.textTertiary)),
          ]),
          const SizedBox(height: SpacingTokens.p3),

          _buildSelector('Base Background', 'The deepest canvas of the app', _bgColor, () => _openColorPicker('Base Background', _bgColor, (c) => setState(() => _bgColor = c))),
          const SizedBox(height: SpacingTokens.p3),
          _buildSelector('Surface / Cards', 'Cards, modals, and list tiles', _cardColor, () => _openColorPicker('Surface Cards', _cardColor, (c) => setState(() => _cardColor = c))),
          const SizedBox(height: SpacingTokens.p3),
          _buildSelector('Primary Accent', 'Buttons, active borders, highlights', _primaryColor, () => _openColorPicker('Primary Accent', _primaryColor, (c) => setState(() => _primaryColor = c))),
          const SizedBox(height: SpacingTokens.p3),
          _buildSelector('Secondary Accent', 'Gradients, charts, and callouts', _secondaryColor, () => _openColorPicker('Secondary Accent', _secondaryColor, (c) => setState(() => _secondaryColor = c))),
          const SizedBox(height: SpacingTokens.p3),
          _buildSelector('Income / Gain', 'Positive transaction amounts and income', _incomeColor, () => _openColorPicker('Income Color', _incomeColor, (c) => setState(() => _incomeColor = c))),
          const SizedBox(height: SpacingTokens.p3),
          _buildSelector('Expense / Loss', 'Negative amounts and expense indicators', _expenseColor, () => _openColorPicker('Expense Color', _expenseColor, (c) => setState(() => _expenseColor = c))),
          const SizedBox(height: SpacingTokens.p6),

          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            icon: const Icon(Icons.check_rounded),
            label: const Text('Apply Custom Theme'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor, foregroundColor: _primaryColor.computeLuminance() > 0.5 ? Colors.black : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => _saveAndApply(appState),
          )),
          const SizedBox(height: 80),
        ]),
      ),
    ));
  }

  Widget _buildSelector(String title, String subtitle, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(padding: const EdgeInsets.all(SpacingTokens.p4), child: Row(children: [
        // Color swatch with hex text
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12, width: 1),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 4))]),
          ),
        ),
        const SizedBox(width: SpacingTokens.p3),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextTokens.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text('#${_colorToHex(color)}', style: TextStyle(color: color, fontSize: 11, fontFamily: 'monospace', fontWeight: FontWeight.w600)),
        ])),
        Column(children: [
          Icon(Icons.colorize_rounded, color: AnalysisColors.textSecondary, size: 20),
          const SizedBox(height: 4),
          Text('Edit', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 10)),
        ]),
      ])),
    );
  }
}

class _LivePreviewCard extends StatelessWidget {
  final Color bg, card, primary, secondary, income, expense;
  const _LivePreviewCard({required this.bg, required this.card, required this.primary, required this.secondary, required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AnalysisColors.layer1, borderRadius: BorderRadius.circular(16), border: Border.all(color: AnalysisColors.borderDefault)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.preview_rounded, color: AnalysisColors.textTertiary, size: 14),
          const SizedBox(width: 6),
          Text('LIVE PREVIEW', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 11, letterSpacing: 1.5)),
        ]),
        const SizedBox(height: 12),
        // Mini app mockup
        Container(
          height: 100,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            // Left: mini sidebar
            Container(width: 40, decoration: BoxDecoration(color: card, borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12))),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(width: 20, height: 20, decoration: BoxDecoration(color: primary.withValues(alpha: 0.3), shape: BoxShape.circle)),
                const SizedBox(height: 8),
                Container(width: 14, height: 3, decoration: BoxDecoration(color: secondary.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 4),
                Container(width: 14, height: 3, decoration: BoxDecoration(color: secondary.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(2))),
              ])),
            // Right: mini content
            Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              // Mock hero
              Container(height: 18, decoration: BoxDecoration(
                gradient: LinearGradient(colors: [primary.withValues(alpha: 0.3), secondary.withValues(alpha: 0.15)]),
                borderRadius: BorderRadius.circular(6),
              )),
              const SizedBox(height: 4),
              // Mock stats row
              Row(children: [
                Expanded(child: Container(height: 24, decoration: BoxDecoration(color: income.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(6)),
                  child: Center(child: Text('Income', style: TextStyle(color: income, fontSize: 8, fontWeight: FontWeight.w700))))),
                const SizedBox(width: 6),
                Expanded(child: Container(height: 24, decoration: BoxDecoration(color: expense.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(6)),
                  child: Center(child: Text('Expense', style: TextStyle(color: expense, fontSize: 8, fontWeight: FontWeight.w700))))),
              ]),
              const SizedBox(height: 4),
              // Mock button
              Container(height: 14, decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(4)),
                child: Center(child: Text('Button', style: TextStyle(color: primary.computeLuminance() > 0.5 ? Colors.black : Colors.white, fontSize: 7, fontWeight: FontWeight.w700)))),
            ]))),
          ]),
        ),
      ]),
    );
  }
}
