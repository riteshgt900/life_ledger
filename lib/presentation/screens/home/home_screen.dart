import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:life_ledger/core/utils/formatting_utils.dart';
import 'package:life_ledger/core/theme/app_theme.dart';
import 'package:life_ledger/core/theme/text_tokens.dart';
import 'package:life_ledger/core/theme/spacing.dart';
import 'package:life_ledger/core/utils/app_state.dart';
import 'package:life_ledger/core/components/glass_card.dart';
import 'package:life_ledger/core/components/timeline_event_card.dart';
import '../search/search_screen.dart';
import '../ai/ai_chat_screen.dart';
import '../timeline/timeline_screen.dart';
import '../budget/budget_screen.dart';
import '../bills/bill_reminder_screen.dart';
import '../savings/savings_goal_screen.dart';
import '../event_detail/event_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (state.isLoading) {
          return Scaffold(
            backgroundColor: AnalysisColors.layer0,
            body: Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary)),
          );
        }

        return Scaffold(
          backgroundColor: AnalysisColors.layer0,
          body: CustomScrollView(
            slivers: [
              _buildAppBar(context, state),
              SliverToBoxAdapter(
                child: Animate(
                  child: _buildHeroCard(context, state),
                ).fadeIn(duration: 600.ms)
                 .slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
              ),
              SliverToBoxAdapter(
                child: Animate(
                  child: _buildQuickActions(context, state),
                ).fade(delay: 150.ms, duration: 600.ms).slideY(begin: 0.1, end: 0),
              ),
              SliverToBoxAdapter(
                child: Animate(
                  child: _buildAINudge(context, state),
                ).fade(delay: 200.ms, duration: 500.ms),
              ),
              SliverToBoxAdapter(
                child: Animate(
                  child: _buildUpcomingBills(context, state),
                ).fade(delay: 250.ms, duration: 500.ms),
              ),
              SliverToBoxAdapter(
                child: Animate(
                  child: _buildSavingsProgress(context, state),
                ).fade(delay: 300.ms, duration: 500.ms),
              ),
              SliverToBoxAdapter(
                child: Animate(
                  child: _buildSectionHeader(context, 'Recent Activity', onSeeAllTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => TimelineScreen()));
                  }),
                ).fade(delay: 350.ms),
              ),
              _buildRecentEvents(context, state),
              SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
        );
      },
    );
  }

  // ── App Bar ──────────────────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context, AppState state) {
    return SliverAppBar(
      backgroundColor: AnalysisColors.layer0,
      floating: true,
      pinned: false,
      elevation: 0,
      expandedHeight: 80,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.symmetric(horizontal: SpacingTokens.p4, vertical: SpacingTokens.p4),
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.auto_stories_rounded, size: 18, color: Colors.white),
            ),
            SizedBox(width: SpacingTokens.p3),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text('Life Ledger', style: TextTokens.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AnalysisColors.accentTertiary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                    child: Row(children: [
                      Icon(Icons.local_fire_department_rounded, size: 14, color: AnalysisColors.accentTertiary),
                      SizedBox(width: 2),
                      Text(state.currentStreak.toString(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AnalysisColors.accentTertiary)),
                    ]),
                  ),
                ]),
                Text('Your Story', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary)),
              ],
            ),
            Spacer(),
            IconButton(
              icon: Icon(Icons.search_rounded, color: AnalysisColors.textSecondary),
              tooltip: 'Search transactions',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SearchScreen())),
            ),
          ],
        ),
      ),
    );
  }

  // ── Hero Card ────────────────────────────────────────────────────────────────
  Widget _buildHeroCard(BuildContext context, AppState state) {
    final netSavings = state.monthlySavings;
    final isPositive = netSavings >= 0;
    final budgetUsed = state.monthlyIncome > 0 ? (state.monthlyExpense / state.monthlyIncome) : 0.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: SpacingTokens.p4, vertical: SpacingTokens.p2),
      child: GlassCard(
        enableShimmer: true,
        gradient: AppTheme.cardGradient,
        borderRadius: SpacingTokens.r5,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              IconButton(icon: Icon(Icons.chevron_left, color: AnalysisColors.textSecondary), padding: EdgeInsets.zero, constraints: BoxConstraints(), tooltip: 'Previous month', onPressed: () => state.goToPreviousMonth()),
              SizedBox(width: 8),
              Text(DateFormat('MMMM yyyy').format(state.selectedDate).toUpperCase(),
                  style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textPrimary, letterSpacing: 1.2)),
              SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.chevron_right, color: AnalysisColors.textSecondary), padding: EdgeInsets.zero, constraints: BoxConstraints(),
                tooltip: 'Next month',
                onPressed: () { if (state.selectedDate.isBefore(DateTime(DateTime.now().year, DateTime.now().month, 1))) state.goToNextMonth(); },
              ),
            ]),
            // Ask AI pill button
            GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AIChatScreen())),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: AnalysisColors.accentPrimary.withOpacity(0.35), blurRadius: 8, offset: Offset(0, 3))],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.auto_awesome_rounded, size: 14, color: Colors.white),
                  SizedBox(width: 5),
                  Text('Ask AI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                ]),
              ),
            ),
          ]),
          SizedBox(height: SpacingTokens.p2),
          SizedBox(
            height: 48,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                AppFormat.smartCurrency(netSavings),
                style: TextTokens.amountXL.copyWith(
                  color: isPositive ? AnalysisColors.accentSecondary : AnalysisColors.expense,
                ),
              ),
            ),
          ),
          SizedBox(height: SpacingTokens.p4),
          Row(children: [
            _buildHeroStat('Income', state.monthlyIncome, AnalysisColors.income, Icons.arrow_downward),
            Container(height: 30, width: 1, color: AnalysisColors.textPrimary.withOpacity(0.1), margin: EdgeInsets.symmetric(horizontal: SpacingTokens.p4)),
            _buildHeroStat('Expense', state.monthlyExpense, AnalysisColors.expense, Icons.arrow_upward),
            Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('Budget', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textSecondary)),
              SizedBox(height: 4),
              SizedBox(
                width: 60,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: budgetUsed.clamp(0.0, 1.0),
                    minHeight: 6,
                    backgroundColor: AnalysisColors.layer4,
                    color: budgetUsed > 1 ? AnalysisColors.expense : (budgetUsed > 0.8 ? AnalysisColors.accentTertiary : AnalysisColors.accentPrimary),
                  ),
                ),
              ),
              SizedBox(height: 2),
              Text('${(budgetUsed * 100).toStringAsFixed(0)}%', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary, fontSize: 10)),
            ]),
          ]),
        ]),
      ),
    );
  }

  Widget _buildHeroStat(String label, double amount, Color color, IconData icon) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: 12, color: color.withOpacity(0.8)),
        SizedBox(width: 4),
        Text(label, style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textSecondary)),
      ]),
      SizedBox(height: 2),
      Text(AppFormat.compactCurrency(amount), style: TextTokens.amountS.copyWith(color: AnalysisColors.textPrimary)),
    ]);
  }

  // ── Quick Actions ────────────────────────────────────────────────────────────
  Widget _buildQuickActions(BuildContext context, AppState state) {
    final actions = [
      _QA('Budget', Icons.pie_chart_rounded, AnalysisColors.accentPurple, () => Navigator.push(context, MaterialPageRoute(builder: (_) => BudgetScreen()))),
      _QA('Bills', Icons.receipt_long_rounded, AnalysisColors.accentTertiary, () => Navigator.push(context, MaterialPageRoute(builder: (_) => BillReminderScreen()))),
      _QA('Savings', Icons.savings_rounded, AnalysisColors.income, () => Navigator.push(context, MaterialPageRoute(builder: (_) => SavingsGoalScreen()))),
      _QA('Timeline', Icons.list_alt_rounded, AnalysisColors.accentPrimary, () => Navigator.push(context, MaterialPageRoute(builder: (_) => TimelineScreen()))),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p2, SpacingTokens.p4, 0),
      child: Row(children: actions.asMap().entries.map((e) {
        final i = e.key; final a = e.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < actions.length - 1 ? 8 : 0),
            child: GestureDetector(
              onTap: a.onTap,
              child: Animate(
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: a.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: a.color.withOpacity(0.2), width: 0.5),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(a.icon, color: a.color, size: 20),
                    SizedBox(height: 4),
                    Text(a.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
                  ]),
                ),
              ).fade(duration: 400.ms, delay: (i * 60).ms).scale(begin: Offset(0.9, 0.9), end: Offset(1, 1)),
            ),
          ),
        );
      }).toList()),
    );
  }

  // ── AI Nudge Card ────────────────────────────────────────────────────────────
  Widget _buildAINudge(BuildContext context, AppState state) {
    final budgetUsed = state.monthlyIncome > 0 ? (state.monthlyExpense / state.monthlyIncome) * 100 : 0.0;
    // Compute upcoming bills using due_day (int 1-31)
    final now = DateTime.now();
    final upcomingBills = state.billReminders.where((b) {
      final isPaidMs = b['last_paid_at'] as int?;
      final isPaidThisMonth = isPaidMs != null &&
          DateTime.fromMillisecondsSinceEpoch(isPaidMs).month == now.month &&
          DateTime.fromMillisecondsSinceEpoch(isPaidMs).year == now.year;
      if (isPaidThisMonth) return false;
      final dueDay = b['due_day'] as int?;
      if (dueDay == null) return false;
      // Compute next due date this month or next month
      final thisMonthDue = DateTime(now.year, now.month, dueDay.clamp(1, 28));
      final daysLeft = thisMonthDue.difference(DateTime(now.year, now.month, now.day)).inDays;
      return daysLeft >= 0 && daysLeft <= 7;
    }).toList();

    String nudgeText;
    IconData nudgeIcon;
    Color nudgeColor;

    if (upcomingBills.isNotEmpty) {
      nudgeText = '${upcomingBills.length} bill${upcomingBills.length > 1 ? 's' : ''} due this week — stay ahead!';
      nudgeIcon = Icons.notifications_active_rounded;
      nudgeColor = AnalysisColors.accentTertiary;
    } else if (budgetUsed > 90) {
      nudgeText = 'You\'ve used ${budgetUsed.toStringAsFixed(0)}% of your budget — be mindful!';
      nudgeIcon = Icons.warning_amber_rounded;
      nudgeColor = AnalysisColors.expense;
    } else if (budgetUsed > 70) {
      nudgeText = 'Good pace — ${(100 - budgetUsed).toStringAsFixed(0)}% budget remaining for the month.';
      nudgeIcon = Icons.trending_up_rounded;
      nudgeColor = AnalysisColors.accentTertiary;
    } else {
      nudgeText = 'Great job! You\'re on track to save this month. Keep it up';
      nudgeIcon = Icons.check_circle_outline_rounded;
      nudgeColor = AnalysisColors.income;
    }

    if (state.monthlyIncome == 0 && state.monthlyExpense == 0) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p3, SpacingTokens.p4, 0),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: nudgeColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: nudgeColor.withOpacity(0.25), width: 0.5),
        ),
        child: Row(children: [
          Icon(nudgeIcon, color: nudgeColor, size: 20),
          SizedBox(width: 10),
          Expanded(child: Text(nudgeText, style: TextStyle(fontSize: 12, color: AnalysisColors.textPrimary, fontWeight: FontWeight.w500))),
          Icon(Icons.auto_awesome_rounded, size: 14, color: AnalysisColors.textTertiary),
        ]),
      ),
    );
  }

  // ── Upcoming Bills ───────────────────────────────────────────────────────────
  Widget _buildUpcomingBills(BuildContext context, AppState state) {
    final now = DateTime.now();
    final upcoming = state.billReminders.where((b) {
      final isPaidMs = b['last_paid_at'] as int?;
      final isPaidThisMonth = isPaidMs != null &&
          DateTime.fromMillisecondsSinceEpoch(isPaidMs).month == now.month &&
          DateTime.fromMillisecondsSinceEpoch(isPaidMs).year == now.year;
      if (isPaidThisMonth) return false;
      final dueDay = b['due_day'] as int?;
      if (dueDay == null) return false;
      final thisMonthDue = DateTime(now.year, now.month, dueDay.clamp(1, 28));
      final daysLeft = thisMonthDue.difference(DateTime(now.year, now.month, now.day)).inDays;
      return daysLeft >= 0 && daysLeft <= 14;
    }).take(2).toList();

    if (upcoming.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p3, SpacingTokens.p4, 0),
      child: GlassCard(
        backgroundColor: AnalysisColors.layer2,
        hasBorder: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Upcoming Bills', style: TextTokens.textTheme.titleSmall),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BillReminderScreen())),
              child: Text('See All', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.accentPrimary)),
            ),
          ]),
          SizedBox(height: SpacingTokens.p3),
          ...upcoming.map((b) {
            final now = DateTime.now();
            final dueDay = (b['due_day'] as int?)?.clamp(1, 28) ?? 1;
            final thisMonthDue = DateTime(now.year, now.month, dueDay);
            final daysLeft = thisMonthDue.difference(DateTime(now.year, now.month, now.day)).inDays;
            final amt = (b['amount'] as num?)?.toDouble() ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: daysLeft <= 3 ? AnalysisColors.expense : AnalysisColors.accentTertiary, shape: BoxShape.circle)),
                SizedBox(width: 10),
                Expanded(child: Text(b['title'] ?? 'Bill', style: TextTokens.textTheme.bodyMedium)),
                Text('₹${NumberFormat.compact().format(amt)}', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)),
                SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: (daysLeft <= 3 ? AnalysisColors.expense : AnalysisColors.accentTertiary).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                  child: Text(daysLeft == 0 ? 'Today' : 'in ${daysLeft}d', style: TextStyle(fontSize: 11, color: daysLeft <= 3 ? AnalysisColors.expense : AnalysisColors.accentTertiary, fontWeight: FontWeight.w600)),
                ),
              ]),
            );
          }),
        ]),
      ),
    );
  }

  // ── Savings Progress ─────────────────────────────────────────────────────────
  Widget _buildSavingsProgress(BuildContext context, AppState state) {
    final goals = state.savingsGoals.where((g) => (g['is_achieved'] ?? 0) == 0).take(2).toList();
    if (goals.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p3, SpacingTokens.p4, 0),
      child: GlassCard(
        backgroundColor: AnalysisColors.layer2,
        hasBorder: true,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Savings Goals', style: TextTokens.textTheme.titleSmall),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SavingsGoalScreen())),
              child: Text('See All', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.accentPrimary)),
            ),
          ]),
          SizedBox(height: SpacingTokens.p3),
          ...goals.map((g) {
            final target = (g['target_amount'] as num?)?.toDouble() ?? 1;
            final saved = (g['current_amount'] as num?)?.toDouble() ?? 0;
            final ratio = (saved / target).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Expanded(child: Text(g['name'] ?? 'Goal', style: TextTokens.textTheme.labelMedium, overflow: TextOverflow.ellipsis)),
                  Text('${(ratio * 100).toStringAsFixed(0)}%', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.income, fontWeight: FontWeight.w700)),
                ]),
                SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: ratio, minHeight: 6, backgroundColor: AnalysisColors.layer4, color: AnalysisColors.income),
                ),
                SizedBox(height: 2),
                Text('₹${NumberFormat.compact().format(saved)} of ₹${NumberFormat.compact().format(target)}',
                    style: TextStyle(fontSize: 10, color: AnalysisColors.textTertiary)),
              ]),
            );
          }),
        ]),
      ),
    );
  }

  // ── Section Header ───────────────────────────────────────────────────────────
  Widget _buildSectionHeader(BuildContext context, String title, {VoidCallback? onSeeAllTap}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p6, SpacingTokens.p4, SpacingTokens.p6, SpacingTokens.p2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textPrimary)),
        if (onSeeAllTap != null)
          GestureDetector(
            onTap: onSeeAllTap,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text('See All', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.accentPrimary)),
            ),
          ),
      ]),
    );
  }

  // ── Recent Events ────────────────────────────────────────────────────────────
  Widget _buildRecentEvents(BuildContext context, AppState state) {
    final recentEvents = state.allEvents.take(5).toList();

    if (recentEvents.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('No recent activity', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary))),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final event = recentEvents[index];
          return Animate(
            child: TimelineEventCard(
              event: event,
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)));
              },
              onDelete: () => state.deleteEvent(event.id),
            ),
          ).fadeIn(delay: (400 + index * 80).ms, duration: 600.ms)
           .slideX(begin: 0.05, end: 0, curve: Curves.easeOutQuad);
        },
        childCount: recentEvents.length,
      ),
    );
  }
}

class _QA {
  final String label; final IconData icon; final Color color; final VoidCallback onTap;
  _QA(this.label, this.icon, this.color, this.onTap);
}
