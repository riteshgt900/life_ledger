import 'package:flutter/material.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';

class EcosystemScreen extends StatelessWidget {
  const EcosystemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Ecosystem & Widgets', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        children: [
          Text('Polish & Ecosystem', style: TextTokens.textTheme.titleLarge),
          const SizedBox(height: SpacingTokens.p4),
          _tile('Home Widgets', 'Quick-glance Android widgets', Icons.widgets_rounded, AnalysisColors.accentPrimary),
          const SizedBox(height: SpacingTokens.p3),
          _tile('Multi-Profile', 'Switch between family profiles', Icons.switch_account_rounded, AnalysisColors.income),
          const SizedBox(height: SpacingTokens.p3),
          _tile('Custom Icons', 'Personalize app appearance', Icons.palette_rounded, AnalysisColors.catFood),
          const SizedBox(height: SpacingTokens.p3),
          _tile('Wear OS', 'Sync with smartwatch', Icons.watch_rounded, AnalysisColors.accentTertiary),
        ],
      ),
    );
  }

  Widget _tile(String title, String subtitle, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p4),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 26)),
          const SizedBox(width: SpacingTokens.p4),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextTokens.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
          ])),
          Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary),
        ],
      ),
    );
  }
}
