import 'package:flutter/material.dart';

import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../wealth/fire_calculator_screen.dart';
import 'year_in_review_screen.dart';
import 'cross_domain_screen.dart';
import 'ai_life_coach_screen.dart';

class AIReportingScreen extends StatelessWidget {
  const AIReportingScreen({super.key});

  void _nav(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('AI & Reporting', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(SpacingTokens.p4),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AnalysisColors.accentPrimary.withOpacity(0.2), AnalysisColors.catFood.withOpacity(0.1)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Icon(Icons.insights_rounded, color: AnalysisColors.accentPrimary, size: 40),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('AI Insights & Reports', style: TextTokens.textTheme.titleLarge),
                Text('Deep analysis powered by your Life Ledger data', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
              ])),
            ]),
          ),
          const SizedBox(height: SpacingTokens.p4),

          Text('Reports', style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textSecondary)),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'FIRE Dashboard', 'Financial independence calculator', Icons.local_fire_department_rounded, AnalysisColors.expense, const FireCalculatorScreen()),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'Year In Review', 'Annual summary across all life domains', Icons.calendar_month_rounded, AnalysisColors.accentPrimary, const YearInReviewScreen()),
          const SizedBox(height: SpacingTokens.p4),

          Text('Insights', style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textSecondary)),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'Cross-Domain Insights', 'Spending · Mood · Sleep · Actions', Icons.bubble_chart_rounded, AnalysisColors.income, const CrossDomainScreen()),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'AI Life Coach', 'Personalized AI advice from your data', Icons.psychology_alt_rounded, AnalysisColors.catFood, const AILifeCoachScreen()),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, String title, String subtitle, IconData icon, Color color, Widget destination) {
    return GestureDetector(
      onTap: () => _nav(context, destination),
      child: GlassCard(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle), child: Icon(icon, color: color, size: 26)),
          const SizedBox(width: SpacingTokens.p4),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextTokens.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
          ])),
          Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary),
        ]),
      ),
    );
  }
}
