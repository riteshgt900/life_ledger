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
          Container(
            padding: const EdgeInsets.all(SpacingTokens.p4),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AnalysisColors.accentSecondary.withValues(alpha: 0.2), AnalysisColors.accentPrimary.withValues(alpha: 0.05)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Icon(Icons.widgets_rounded, color: AnalysisColors.accentSecondary, size: 40),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Ecosystem & Polish', style: TextTokens.textTheme.titleLarge),
                Text('Platform integrations & personalization', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
              ])),
            ]),
          ),
          const SizedBox(height: SpacingTokens.p4),
          Text('Coming Soon', style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textTertiary)),
          const SizedBox(height: SpacingTokens.p3),
          _featureTile('Home Widgets', 'Quick-glance Android widgets on your home screen', Icons.widgets_rounded, AnalysisColors.accentPrimary),
          const SizedBox(height: SpacingTokens.p3),
          _featureTile('Multi-Profile', 'Switch between family member profiles', Icons.switch_account_rounded, AnalysisColors.income),
          const SizedBox(height: SpacingTokens.p3),
          _featureTile('Custom Icons', 'Personalize your app icon & appearance', Icons.palette_rounded, AnalysisColors.catFood),
          const SizedBox(height: SpacingTokens.p3),
          _featureTile('Wear OS', 'Sync quick logs with your smartwatch', Icons.watch_rounded, AnalysisColors.accentTertiary),
          const SizedBox(height: SpacingTokens.p6),
          Container(
            padding: const EdgeInsets.all(SpacingTokens.p4),
            decoration: BoxDecoration(color: AnalysisColors.layer1, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Icon(Icons.info_outline_rounded, color: AnalysisColors.textTertiary),
              const SizedBox(width: 12),
              Expanded(child: Text('These platform integrations require native Android/iOS extensions. They are planned for a future release.', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary))),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _featureTile(String title, String subtitle, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p4),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withValues(alpha: 0.08), shape: BoxShape.circle), child: Icon(icon, color: color.withValues(alpha: 0.5), size: 24)),
        const SizedBox(width: SpacingTokens.p3),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textSecondary)),
          Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textTertiary)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: AnalysisColors.layer2, borderRadius: BorderRadius.circular(6)),
          child: Text('Planned', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 11)),
        ),
      ]),
    );
  }
}
