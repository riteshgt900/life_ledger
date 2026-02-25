import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import 'time_tracker_screen.dart';
import 'habit_planner_screen.dart';
import 'vision_board_screen.dart';

class ProductivityHubScreen extends StatelessWidget {
  const ProductivityHubScreen({super.key});

  void _nav(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Time & Productivity', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          final timeLogs = state.todayTimeLogs.length;
          final totalTimeMins = state.todayTimeLogs.fold<int>(0, (sum, log) => sum + log.durationMins);
          final habitCompletions = state.todayHabitCompletions.length;
          final totalHabits = state.habits.length;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(SpacingTokens.p4),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text('Today\'s Productivity', style: TextTokens.textTheme.titleLarge),
                    const SizedBox(height: SpacingTokens.p4),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            label: 'Focus Time',
                            value: '${totalTimeMins ~/ 60}h ${totalTimeMins % 60}m',
                            icon: Icons.timer_rounded,
                            color: AnalysisColors.income,
                            iconBg: AnalysisColors.income.withOpacity(0.1),
                          ),
                        ),
                        const SizedBox(width: SpacingTokens.p3),
                        Expanded(
                          child: _SummaryCard(
                            label: 'Habits Done',
                            value: '$habitCompletions / $totalHabits',
                            icon: Icons.check_circle_rounded,
                            color: AnalysisColors.accentPrimary,
                            iconBg: AnalysisColors.accentPrimary.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: SpacingTokens.p6),
                    Text('Tools', style: TextTokens.textTheme.titleLarge),
                    const SizedBox(height: SpacingTokens.p4),
                    
                    _ToolItem(
                      title: 'Time Tracker',
                      subtitle: 'Log focused deep work sessions',
                      icon: Icons.hourglass_bottom_rounded,
                      color: AnalysisColors.income,
                      onTap: () => _nav(context, const TimeTrackerScreen()),
                    ),
                    const SizedBox(height: SpacingTokens.p3),
                    _ToolItem(
                      title: 'Habit Planner',
                      subtitle: 'Stack habits and track streaks',
                      icon: Icons.repeat_rounded,
                      color: AnalysisColors.accentPrimary,
                      onTap: () => _nav(context, const HabitPlannerScreen()),
                    ),
                    const SizedBox(height: SpacingTokens.p3),
                    _ToolItem(
                      title: 'Vision Board',
                      subtitle: 'Pin your goals and motivations',
                      icon: Icons.visibility_rounded,
                      color: AnalysisColors.catFood,
                      onTap: () => _nav(context, const VisionBoardScreen()),
                    ),
                  ]),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color iconBg;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.iconBg,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 16),
              )
            ],
          ),
          const SizedBox(height: SpacingTokens.p2),
          Text(value, style: TextTokens.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _ToolItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: SpacingTokens.p4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextTokens.textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
