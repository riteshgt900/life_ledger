import 'package:flutter/material.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';

class LearningHubScreen extends StatelessWidget {
  const LearningHubScreen({super.key});

  void _nav(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Learning & Career', style: TextTokens.textTheme.headlineSmall),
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
          Text('Learning & Career', style: TextTokens.textTheme.titleLarge),
          const SizedBox(height: SpacingTokens.p4),
          _buildTile(context, 'Learning Log', 'Track courses, books & skills', Icons.school_rounded, AnalysisColors.accentPrimary),
          const SizedBox(height: SpacingTokens.p3),
          _buildTile(context, 'Career Timeline', 'Milestones, interviews & promotions', Icons.work_history_rounded, AnalysisColors.income),
          const SizedBox(height: SpacingTokens.p3),
          _buildTile(context, 'Home Tasks', 'Maintenance & repair tracker', Icons.home_repair_service_rounded, AnalysisColors.accentTertiary),
          const SizedBox(height: SpacingTokens.p3),
          _buildTile(context, 'Vehicle Logs', 'Service, fuel & insurance records', Icons.directions_car_filled_rounded, AnalysisColors.expenseDim),
        ],
      ),
    );
  }

  Widget _buildTile(BuildContext context, String title, String subtitle, IconData icon, Color color) {
    return GestureDetector(
      onTap: () {},
      child: GlassCard(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: SpacingTokens.p4),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextTokens.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
