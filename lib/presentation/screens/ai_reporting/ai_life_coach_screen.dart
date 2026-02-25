import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/services/ai_service.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';

class AILifeCoachScreen extends StatefulWidget {
  const AILifeCoachScreen({super.key});
  @override
  State<AILifeCoachScreen> createState() => _AILifeCoachScreenState();
}

class _AILifeCoachScreenState extends State<AILifeCoachScreen> {
  bool _isLoading = false;
  String? _advice;
  String? _error;
  final List<String> _promptTypes = [
    'Financial health overview',
    'Habit & productivity tips',
    'Health & sleep advice',
    'Life balance insights',
  ];
  String _selectedPrompt = 'Financial health overview';

  Future<void> _getAdvice(AppState state) async {
    setState(() { _isLoading = true; _advice = null; _error = null; });

    // Build context from AppState
    final income = state.monthlyIncome;
    final expense = state.monthlyExpense;
    final savings = state.monthlySavings;
    final savingsRate = income > 0 ? (savings / income * 100).toStringAsFixed(0) : 'N/A';
    final habits = state.habits.map((h) => h.name).take(5).join(', ');
    final completions = state.todayHabitCompletions.length;
    final totalHabits = state.habits.length;
    final sleepLog = state.todaySleepLog;
    final sleepHours = sleepLog != null ? (sleepLog.durationMins / 60.0).toStringAsFixed(1) : 'not logged';
    final sleepQuality = sleepLog?.quality.toString() ?? 'N/A';
    final mood = state.todayMoodEntries.isNotEmpty ? state.todayMoodEntries.last.moodScore.toString() : 'not logged';
    final wishlistCount = state.wishlistItems.where((w) => !w.isPurchased).length;
    final urgentReturns = state.returnTrackers.where((r) => !r.isReturned && r.returnDeadline.difference(DateTime.now()).inDays <= 3).length;

    final context = '''
User life data summary:
- Monthly Income: ₹${income.toStringAsFixed(0)}, Expense: ₹${expense.toStringAsFixed(0)}, Savings Rate: $savingsRate%
- Habits: $totalHabits total, $completions completed today. Habits: $habits
- Sleep last night: ${sleepHours}h, quality: $sleepQuality/10
- Mood today: $mood/5
- Wishlist items pending: $wishlistCount
- Urgent return deadlines: $urgentReturns
''';

    final prompt = '''
You are a personal life coach AI. Based on the following user data, give a warm, personalized, actionable coaching response for: "$_selectedPrompt".
Be specific, positive, and limit to 3-4 concise bullet points.

$context
''';

    try {
      final service = AIService();
      final response = await service.sendMessage(prompt);
      if (mounted) setState(() { _advice = response; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'Could not connect to AI. Check your API key in Settings.'; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('AI Life Coach', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        return ListView(padding: const EdgeInsets.all(SpacingTokens.p4), children: [
          // Hero card
          Container(
            padding: const EdgeInsets.all(SpacingTokens.p5),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AnalysisColors.catFood.withOpacity(0.25), AnalysisColors.accentPrimary.withOpacity(0.1)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(children: [
              Icon(Icons.psychology_alt_rounded, size: 56, color: AnalysisColors.catFood),
              const SizedBox(height: 12),
              Text('Your Personal AI Coach', style: TextTokens.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Get personalized advice based on your real Life Ledger data', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary), textAlign: TextAlign.center),
            ]),
          ),
          const SizedBox(height: SpacingTokens.p4),

          // Topic selector
          Text('What would you like advice on?', style: TextTokens.textTheme.titleMedium),
          const SizedBox(height: SpacingTokens.p3),
          Wrap(spacing: 8, runSpacing: 8, children: _promptTypes.map((type) => GestureDetector(
            onTap: () => setState(() { _selectedPrompt = type; _advice = null; }),
            child: AnimatedContainer(duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedPrompt == type ? AnalysisColors.catFood.withOpacity(0.2) : AnalysisColors.layer1,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _selectedPrompt == type ? AnalysisColors.catFood : AnalysisColors.layer2, width: 1.5),
              ),
              child: Text(type, style: TextStyle(color: _selectedPrompt == type ? AnalysisColors.catFood : AnalysisColors.textSecondary, fontSize: 13)),
            ),
          )).toList()),
          const SizedBox(height: SpacingTokens.p4),

          // Get advice button
          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            icon: _isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.auto_awesome_rounded),
            label: Text(_isLoading ? 'Analyzing your data...' : 'Get Personalized Advice'),
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.catFood, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: _isLoading ? null : () => _getAdvice(state),
          )),
          const SizedBox(height: SpacingTokens.p4),

          // Response
          if (_error != null)
            GlassCard(padding: const EdgeInsets.all(SpacingTokens.p4), child: Row(children: [
              Icon(Icons.error_outline_rounded, color: AnalysisColors.expense, size: 22),
              const SizedBox(width: 12),
              Expanded(child: Text(_error!, style: TextStyle(color: AnalysisColors.textSecondary))),
            ])),

          if (_advice != null)
            GlassCard(padding: const EdgeInsets.all(SpacingTokens.p4), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.auto_awesome_rounded, color: AnalysisColors.catFood, size: 18),
                const SizedBox(width: 8),
                Text('AI Coaching: $_selectedPrompt', style: TextTokens.textTheme.titleSmall?.copyWith(color: AnalysisColors.catFood)),
              ]),
              const Divider(height: 20),
              Text(_advice!, style: TextTokens.textTheme.bodyMedium?.copyWith(height: 1.6, color: AnalysisColors.textPrimary)),
            ])),

          const SizedBox(height: 100),
        ]);
      }),
    );
  }
}
