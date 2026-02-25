import 'package:flutter/material.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import 'learning_log_screen.dart';
import 'career_events_screen.dart';
import 'home_tasks_screen.dart';
import 'vehicle_logs_screen.dart';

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
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        children: [
          Text('Tools', style: TextTokens.textTheme.titleLarge),
          const SizedBox(height: SpacingTokens.p4),
          _tile(context, 'Learning Log', 'Track courses, books & skills', Icons.school_rounded, AnalysisColors.accentPrimary, const LearningLogScreen()),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'Career Events', 'Milestones, interviews & promotions', Icons.work_history_rounded, AnalysisColors.income, const CareerEventsScreen()),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'Home Tasks', 'Maintenance & repair tracker', Icons.home_repair_service_rounded, AnalysisColors.accentTertiary, const HomeTasksScreen()),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'Vehicle Logs', 'Service, fuel & insurance records', Icons.directions_car_filled_rounded, AnalysisColors.expenseDim, const VehicleLogsScreen()),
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
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 26)),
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
