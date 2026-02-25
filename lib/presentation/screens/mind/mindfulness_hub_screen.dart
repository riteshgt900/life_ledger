import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import 'sleep_tracker_screen.dart';
import 'mood_calendar_screen.dart';
import 'journal_screen.dart';
import 'caffeine_tracker_screen.dart';

class MindfulnessHubScreen extends StatelessWidget {
  const MindfulnessHubScreen({super.key});

  void _nav(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Sleep & Mind', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          final sleep = state.todaySleepLog;
          final mood = state.todayMoodEntries.isNotEmpty ? state.todayMoodEntries.first : null;
          final journals = state.todayJournalEntries.length;
          final totalCaffeine = state.todayCaffeineLogs.fold<int>(0, (sum, log) => sum + log.caffeineMg);

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(SpacingTokens.p4),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text('Today\'s State', style: TextTokens.textTheme.titleLarge),
                    const SizedBox(height: SpacingTokens.p4),
                    
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            label: 'Sleep',
                            value: sleep != null ? '${sleep.durationMins ~/ 60}h ${sleep.durationMins % 60}m' : '--:--',
                            icon: Icons.bedtime_rounded,
                            color: AnalysisColors.accentPrimary,
                            iconBg: AnalysisColors.accentPrimary.withOpacity(0.1),
                          ),
                        ),
                        const SizedBox(width: SpacingTokens.p3),
                        Expanded(
                          child: _SummaryCard(
                            label: 'Mood',
                            value: mood != null ? _getMoodLabel(mood.moodScore) : 'Not logged',
                            icon: Icons.mood_rounded,
                            color: AnalysisColors.catFood,
                            iconBg: AnalysisColors.catFood.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SpacingTokens.p3),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            label: 'Caffeine',
                            value: '${totalCaffeine}mg',
                            icon: Icons.coffee_rounded,
                            color: AnalysisColors.expenseDim,
                            iconBg: AnalysisColors.expenseDim.withOpacity(0.1),
                          ),
                        ),
                        const SizedBox(width: SpacingTokens.p3),
                        Expanded(
                          child: _SummaryCard(
                            label: 'Journals',
                            value: '$journals entries',
                            icon: Icons.book_rounded,
                            color: AnalysisColors.income,
                            iconBg: AnalysisColors.income.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: SpacingTokens.p6),
                    Text('Tools', style: TextTokens.textTheme.titleLarge),
                    const SizedBox(height: SpacingTokens.p4),
                    
                    _ToolItem(
                      title: 'Sleep Tracker',
                      subtitle: 'Log and analyze your rest',
                      icon: Icons.bed_rounded,
                      color: AnalysisColors.accentPrimary,
                      onTap: () => _nav(context, const SleepTrackerScreen()),
                    ),
                    const SizedBox(height: SpacingTokens.p3),
                    _ToolItem(
                      title: 'Mood & Energy',
                      subtitle: 'Track your daily mental states',
                      icon: Icons.insights_rounded,
                      color: AnalysisColors.catFood,
                      onTap: () => _nav(context, const MoodCalendarScreen()),
                    ),
                    const SizedBox(height: SpacingTokens.p3),
                    _ToolItem(
                      title: 'Journal',
                      subtitle: 'Gratitude and free-form notes',
                      icon: Icons.menu_book_rounded,
                      color: AnalysisColors.income,
                      onTap: () => _nav(context, const JournalScreen()),
                    ),
                    const SizedBox(height: SpacingTokens.p3),
                    _ToolItem(
                      title: 'Caffeine Tracker',
                      subtitle: 'Monitor intake and clearance',
                      icon: Icons.local_cafe_rounded,
                      color: AnalysisColors.expenseDim,
                      onTap: () => _nav(context, const CaffeineTrackerScreen()),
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

  String _getMoodLabel(int score) {
    switch (score) {
      case 1: return 'Terrible';
      case 2: return 'Poor';
      case 3: return 'Okay';
      case 4: return 'Good';
      case 5: return 'Excellent';
      default: return 'Unknown';
    }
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
