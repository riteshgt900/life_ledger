import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';

class CrossDomainScreen extends StatelessWidget {
  const CrossDomainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Cross-Domain Insights', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final totalIncome = state.monthlyIncome;
        final totalExpense = state.monthlyExpense;
        final netSavings = state.monthlySavings;
        final habits = state.habits;
        final habitsDone = state.todayHabitCompletions.length;
        final habitsTotal = habits.length;
        final habitRate = habitsTotal > 0 ? habitsDone / habitsTotal : 0.0;

        final moods = state.todayMoodEntries;
        final avgMood = moods.isEmpty ? 0.0 : moods.fold<double>(0, (s, m) => s + m.moodScore) / moods.length;

        final sleepLog = state.todaySleepLog;
        final avgSleepMins = sleepLog?.durationMins ?? 0;
        final avgSleep = avgSleepMins / 60.0;
        final sleepQuality = sleepLog?.quality ?? 0;

        final catBreakdown = state.categoryBreakdown;
        final wishlist = state.wishlistItems;
        final returns = state.returnTrackers.where((r) => !r.isReturned).toList();
        final urgentReturns = returns.where((r) => r.returnDeadline.difference(DateTime.now()).inDays <= 3).length;

        return ListView(
          padding: const EdgeInsets.all(SpacingTokens.p4),
          children: [
            Text('This Month At A Glance', style: TextTokens.textTheme.titleLarge),
            const SizedBox(height: SpacingTokens.p4),

            // Finance vs Habits correlation card
            GlassCard(padding: const EdgeInsets.all(SpacingTokens.p4), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _cardHeader('Finance & Habits', Icons.compare_arrows_rounded, AnalysisColors.accentPrimary),
              const SizedBox(height: SpacingTokens.p3),
              _correlationRow('Monthly Savings', '₹${_fmt(netSavings)}', Icons.savings_rounded,
                netSavings >= 0 ? AnalysisColors.income : AnalysisColors.expense),
              _correlationRow('Habit Completion Rate', '${(habitRate * 100).toStringAsFixed(0)}%', Icons.repeat_rounded, AnalysisColors.accentPrimary),
              const SizedBox(height: SpacingTokens.p3),
              if (habitRate >= 0.8 && netSavings >= 0)
                _insightChip('🔥 Great discipline month! High habits + positive savings.', AnalysisColors.income)
              else if (habitRate < 0.5)
                _insightChip('💡 Tip: Build your habit routine to boost financial discipline.', AnalysisColors.accentTertiary)
              else
                _insightChip('📈 Keep going! Consistent habits lead to better financial decisions.', AnalysisColors.accentPrimary),
            ])),
            const SizedBox(height: SpacingTokens.p3),

            // Sleep & Spending card
            GlassCard(padding: const EdgeInsets.all(SpacingTokens.p4), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _cardHeader('Sleep & Well-being', Icons.bedtime_rounded, AnalysisColors.catFood),
              const SizedBox(height: SpacingTokens.p3),
              _correlationRow('Today\'s Sleep', avgSleep > 0 ? '${avgSleep.toStringAsFixed(1)}h (Q: $sleepQuality/10)' : 'Not logged', Icons.nights_stay_rounded,
                avgSleep >= 7 ? AnalysisColors.income : avgSleep > 0 ? AnalysisColors.expense : AnalysisColors.textTertiary),
              _correlationRow('Today\'s Mood', avgMood > 0 ? '${avgMood.toStringAsFixed(1)}/5' : 'Not logged', Icons.mood_rounded,
                avgMood >= 4 ? AnalysisColors.income : avgMood > 0 ? AnalysisColors.accentTertiary : AnalysisColors.textTertiary),
              const SizedBox(height: SpacingTokens.p3),
              if (avgSleep < 6 && avgSleep > 0)
                _insightChip('😴 Low sleep detected. Poor sleep often leads to impulse spending.', AnalysisColors.expense)
              else if (avgMood >= 4)
                _insightChip('😊 Good mood today! You\'re less likely to make emotional purchases.', AnalysisColors.income)
              else
                _insightChip('📊 Log sleep & mood daily for better cross-domain patterns.', AnalysisColors.textSecondary),
            ])),
            const SizedBox(height: SpacingTokens.p3),

            // Spending breakdown
            if (catBreakdown.isNotEmpty) ...[
              GlassCard(padding: const EdgeInsets.all(SpacingTokens.p4), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _cardHeader('Top Spending Categories', Icons.pie_chart_rounded, AnalysisColors.expense),
                const SizedBox(height: SpacingTokens.p3),
                ...catBreakdown.take(5).map((cat) {
                  final name = cat['category'] as String? ?? 'Other';
                  final amt = (cat['total'] as num?)?.toDouble() ?? 0;
                  final pct = totalExpense > 0 ? amt / totalExpense : 0.0;
                  return Padding(padding: const EdgeInsets.only(bottom: 10), child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(name, style: TextTokens.textTheme.bodySmall),
                      Text('₹${_fmt(amt)} (${(pct * 100).toStringAsFixed(0)}%)', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.expense)),
                    ]),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(value: pct.toDouble(), backgroundColor: AnalysisColors.layer2,
                      valueColor: AlwaysStoppedAnimation(AnalysisColors.expense.withOpacity(0.8)), minHeight: 4, borderRadius: BorderRadius.circular(4)),
                  ]));
                }),
              ])),
              const SizedBox(height: SpacingTokens.p3),
            ],

            // Action items
            GlassCard(padding: const EdgeInsets.all(SpacingTokens.p4), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _cardHeader('Action Items', Icons.task_alt_rounded, AnalysisColors.accentTertiary),
              const SizedBox(height: SpacingTokens.p3),
              _actionItem('Wishlist items pending', '${wishlist.where((w) => !w.isPurchased).length} items', Icons.favorite_rounded, AnalysisColors.expense),
              _actionItem('Urgent returns', '$urgentReturns items expire in ≤3 days', Icons.assignment_return_rounded,
                urgentReturns > 0 ? AnalysisColors.expense : AnalysisColors.income),
              _actionItem('Vault documents', '${state.vaultDocuments.where((d) => d.expiryDate != null && d.expiryDate!.difference(DateTime.now()).inDays <= 30).length} expiring soon',
                Icons.description_rounded, AnalysisColors.accentPrimary),
            ])),
            const SizedBox(height: 100),
          ],
        );
      }),
    );
  }

  Widget _cardHeader(String title, IconData icon, Color color) => Row(children: [
    Icon(icon, color: color, size: 18), const SizedBox(width: 8),
    Text(title, style: TextTokens.textTheme.titleMedium?.copyWith(color: color)),
  ]);

  Widget _correlationRow(String label, String value, IconData icon, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 8),
      Expanded(child: Text(label, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary))),
      Text(value, style: TextTokens.textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600)),
    ]),
  );

  Widget _insightChip(String msg, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.3))),
    child: Text(msg, style: TextStyle(color: color, fontSize: 12)),
  );

  Widget _actionItem(String label, String val, IconData icon, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Icon(icon, size: 16, color: color), const SizedBox(width: 8),
      Expanded(child: Text(label, style: TextTokens.textTheme.bodySmall)),
      Text(val, style: TextTokens.textTheme.bodySmall?.copyWith(color: color)),
    ]),
  );

  String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}
