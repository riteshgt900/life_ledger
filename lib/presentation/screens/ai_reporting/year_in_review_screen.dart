import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';

class YearInReviewScreen extends StatefulWidget {
  const YearInReviewScreen({super.key});
  @override
  State<YearInReviewScreen> createState() => _YearInReviewScreenState();
}

class _YearInReviewScreenState extends State<YearInReviewScreen> {
  int _selectedYear = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Year In Review', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
        actions: [
          // Year picker
          Row(children: [
            IconButton(icon: Icon(Icons.chevron_left_rounded, color: AnalysisColors.textPrimary), onPressed: () => setState(() => _selectedYear--)),
            Text('$_selectedYear', style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.accentPrimary)),
            IconButton(
              icon: Icon(Icons.chevron_right_rounded, color: _selectedYear < DateTime.now().year ? AnalysisColors.textPrimary : AnalysisColors.textTertiary),
              onPressed: _selectedYear < DateTime.now().year ? () => setState(() => _selectedYear++) : null),
          ]),
        ],
      ),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        // Analyze all events for selected year
        final yearEvents = state.allEvents.where((e) => e.eventDateTime.year == _selectedYear).toList();
        final totalIncome = yearEvents.where((e) => e.eventType.name == 'income').fold<double>(0, (s, e) => s + (e.financialDetail?.amount ?? 0.0));
        final totalExpense = yearEvents.where((e) => e.eventType.name == 'expense').fold<double>(0, (s, e) => s + (e.financialDetail?.amount ?? 0.0));
        final netSavings = totalIncome - totalExpense;

        // Category breakdown
        final catMap = <String, double>{};
        for (final e in yearEvents.where((e) => e.eventType.name == 'expense')) {
          catMap[e.category] = (catMap[e.category] ?? 0) + (e.financialDetail?.amount ?? 0.0);
        }
        final sortedCats = catMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
        final topCats = sortedCats.take(5).toList();

        // Habit stats
        final habits = state.habits;
        final completions = state.todayHabitCompletions.length;

        // Learning stats
        final totalLearningMins = state.learningLogs.where((l) => l.date.year == _selectedYear).fold<int>(0, (s, l) => s + l.durationMins);
        final totalTimeMins = state.todayTimeLogs.fold<int>(0, (s, l) => s + l.durationMins);

        // Vehicle & docs counts
        final vehicleCount = state.vehicleLogs.where((v) => v.date.year == _selectedYear).length;
        final docCount = state.vaultDocuments.length;

        return ListView(
          padding: const EdgeInsets.all(SpacingTokens.p4),
          children: [
            // Hero summary card
            Container(
              padding: const EdgeInsets.all(SpacingTokens.p5),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [AnalysisColors.accentPrimary.withOpacity(0.3), AnalysisColors.accentSecondary.withOpacity(0.15)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(children: [
                Text('$_selectedYear', style: TextTokens.textTheme.displayMedium?.copyWith(color: AnalysisColors.accentPrimary, fontWeight: FontWeight.w900)),
                Text('Year In Review', style: TextTokens.textTheme.titleLarge?.copyWith(color: AnalysisColors.textSecondary)),
                const SizedBox(height: SpacingTokens.p4),
                Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  _heroStat('Income', '₹${_fmt(totalIncome)}', AnalysisColors.income),
                  _heroStat('Spent', '₹${_fmt(totalExpense)}', AnalysisColors.expense),
                  _heroStat('Saved', '₹${_fmt(netSavings.abs())}', netSavings >= 0 ? AnalysisColors.income : AnalysisColors.expense),
                ]),
              ]),
            ),
            const SizedBox(height: SpacingTokens.p4),

            // Finance section
            _sectionHeader('💰 Finance', Icons.account_balance_wallet_rounded, AnalysisColors.income),
            const SizedBox(height: SpacingTokens.p3),
            Row(children: [
              Expanded(child: _statCard('Transactions', '${yearEvents.length}', Icons.receipt_rounded, AnalysisColors.accentPrimary)),
              const SizedBox(width: SpacingTokens.p3),
              Expanded(child: _statCard('Savings Rate', totalIncome > 0 ? '${((netSavings / totalIncome) * 100).toStringAsFixed(0)}%' : 'N/A', Icons.trending_up_rounded, AnalysisColors.income)),
            ]),
            const SizedBox(height: SpacingTokens.p3),

            // Top spending categories
            if (topCats.isNotEmpty) ...[
              GlassCard(padding: const EdgeInsets.all(SpacingTokens.p4), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Top Spending Categories', style: TextTokens.textTheme.titleMedium),
                const SizedBox(height: SpacingTokens.p3),
                ...topCats.map((entry) {
                  final pct = totalExpense > 0 ? entry.value / totalExpense : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text(entry.key, style: TextTokens.textTheme.bodyMedium),
                        Text('₹${_fmt(entry.value)}', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.expense)),
                      ]),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: pct.toDouble(),
                        backgroundColor: AnalysisColors.layer2,
                        valueColor: AlwaysStoppedAnimation(AnalysisColors.expense.withOpacity(0.7)),
                        minHeight: 4, borderRadius: BorderRadius.circular(4),
                      ),
                    ]),
                  );
                }),
              ])),
              const SizedBox(height: SpacingTokens.p4),
            ],

            // Productivity section
            _sectionHeader('⏱️ Productivity', Icons.timer_rounded, AnalysisColors.accentTertiary),
            const SizedBox(height: SpacingTokens.p3),
            Row(children: [
              Expanded(child: _statCard('Habits', '${habits.length} total', Icons.repeat_rounded, AnalysisColors.accentPrimary)),
              const SizedBox(width: SpacingTokens.p3),
              Expanded(child: _statCard('Learning', '${(totalLearningMins / 60).toStringAsFixed(0)}h', Icons.school_rounded, AnalysisColors.income)),
            ]),
            const SizedBox(height: SpacingTokens.p4),

            // Life section  
            _sectionHeader('🏠 Life Records', Icons.home_rounded, AnalysisColors.catFood),
            const SizedBox(height: SpacingTokens.p3),
            Row(children: [
              Expanded(child: _statCard('Vehicle Logs', '$vehicleCount', Icons.directions_car_rounded, AnalysisColors.expenseDim)),
              const SizedBox(width: SpacingTokens.p3),
              Expanded(child: _statCard('Documents', '$docCount stored', Icons.lock_rounded, AnalysisColors.accentPrimary)),
            ]),
            const SizedBox(height: 100),
          ],
        );
      }),
    );
  }

  Widget _heroStat(String label, String val, Color color) => Column(children: [
    Text(val, style: TextTokens.textTheme.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w800)),
    Text(label, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
  ]);

  Widget _sectionHeader(String title, IconData icon, Color color) => Row(children: [
    Icon(icon, color: color, size: 20),
    const SizedBox(width: 8),
    Text(title, style: TextTokens.textTheme.titleMedium?.copyWith(color: color)),
  ]);

  Widget _statCard(String label, String value, IconData icon, Color color) => GlassCard(
    padding: const EdgeInsets.all(SpacingTokens.p4),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        Text(label, style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textSecondary)),
      ]),
      const SizedBox(height: 6),
      Text(value, style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textPrimary)),
    ]),
  );

  String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}
