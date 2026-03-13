import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/components/glass_card.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/utils/haptic_system.dart';
import '../timeline/timeline_screen.dart';
import '../budget/budget_screen.dart';
import '../bills/bill_reminder_screen.dart';
import '../savings/savings_goal_screen.dart';
import '../tools/subscription_screen.dart';
import '../recurring/recurring_manager_screen.dart';
import '../debt/debt_screen.dart';
import '../analytics/analytics_screen.dart';
import '../tools/export_screen.dart';
import '../search/search_screen.dart';
import '../tools/category_builder_screen.dart';

class FinanceHubScreen extends StatelessWidget {
  const FinanceHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          backgroundColor: AnalysisColors.layer0,
          body: CustomScrollView(
            slivers: [
              _buildAppBar(context, state),
              SliverToBoxAdapter(child: _buildBudgetOverview(context, state)),
              SliverToBoxAdapter(child: _buildSectionLabel('Quick Access')),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: SpacingTokens.p4),
                sliver: SliverGrid(
                  delegate: SliverChildListDelegate(_buildGridItems(context)),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.95,
                    mainAxisSpacing: SpacingTokens.p3,
                    crossAxisSpacing: SpacingTokens.p3,
                  ),
                ),
              ),
              SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context, AppState state) {
    return SliverAppBar(
      backgroundColor: AnalysisColors.layer0,
      floating: true,
      pinned: false,
      expandedHeight: 90,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsets.fromLTRB(SpacingTokens.p4, 0, SpacingTokens.p4, SpacingTokens.p4),
        title: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Finance', style: TextTokens.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            Text(
              '${NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹').format(state.monthlySavings)} saved this month',
              style: TextTokens.textTheme.labelSmall?.copyWith(color: state.monthlySavings >= 0 ? AnalysisColors.income : AnalysisColors.expense),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.manage_search_rounded, color: AnalysisColors.textSecondary),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SearchScreen())),
        ),
      ],
    );
  }

  Widget _buildBudgetOverview(BuildContext context, AppState state) {
    final budgets = state.budgets.take(3).toList();
    if (budgets.isEmpty) return const SizedBox.shrink();

    final budgetCard = Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p2, SpacingTokens.p4, 0),
      child: GlassCard(
        enableShimmer: true,
        gradient: AppTheme.cardGradient,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Budget Overview', style: TextTokens.textTheme.titleSmall),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BudgetScreen())),
                  child: Text('See All', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.accentPrimary)),
                ),
              ],
            ),
            SizedBox(height: SpacingTokens.p3),
            ...budgets.map((b) {
              final limit = (b['limit_amount'] as num?)?.toDouble() ?? 1;
              final spent = state.monthlySpentByCategory[b['category']] ?? 0;
              final ratio = (spent / limit).clamp(0.0, 1.0);
              final over = spent > limit;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(b['category'] ?? '', style: TextTokens.textTheme.labelMedium, overflow: TextOverflow.ellipsis)),
                      Text(
                        '${NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹').format(spent)} / ${NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹').format(limit)}',
                        style: TextTokens.textTheme.labelSmall?.copyWith(color: over ? AnalysisColors.expense : AnalysisColors.textSecondary),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: AnalysisColors.layer4,
                      color: over ? AnalysisColors.expense : (ratio > 0.8 ? AnalysisColors.accentTertiary : AnalysisColors.accentPrimary),
                    ),
                  ),
                ]),
              );
            }),
          ],
        ),
      ),
    );

    return Animate(child: budgetCard).fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad);
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p5, SpacingTokens.p4, SpacingTokens.p3),
      child: Text(label.toUpperCase(), style: TextTokens.textTheme.labelSmall?.copyWith(
        color: AnalysisColors.textTertiary, letterSpacing: 1.2,
      )),
    );
  }

  List<Widget> _buildGridItems(BuildContext context) {
    final items = [
      _FItem('Timeline',    Icons.list_alt_rounded,         AnalysisColors.accentPrimary,   () => _nav(context, TimelineScreen())),
      _FItem('Budget',      Icons.pie_chart_rounded,         AnalysisColors.accentPurple,    () => _nav(context, BudgetScreen())),
      _FItem('Bills',       Icons.receipt_long_rounded,      AnalysisColors.accentTertiary,  () => _nav(context, BillReminderScreen())),
      _FItem('Savings',     Icons.savings_rounded,           AnalysisColors.income,          () => _nav(context, SavingsGoalScreen())),
      _FItem('Subscriptions', Icons.autorenew_rounded,       AnalysisColors.expenseDim,      () => _nav(context, SubscriptionScreen())),
      _FItem('Recurring',   Icons.repeat_rounded,            AnalysisColors.accentSecondary, () => _nav(context, RecurringManagerScreen())),
      _FItem('Debts',       Icons.handshake_rounded,         AnalysisColors.expense,         () => _nav(context, DebtScreen())),
      _FItem('Analytics',   Icons.bar_chart_rounded,         AnalysisColors.catEntertainment,() => _nav(context, AnalyticsScreen())),
      _FItem('Export',      Icons.download_rounded,          AnalysisColors.accentSecondaryDim, () => _nav(context, ExportScreen())),
      _FItem('Categories',  Icons.dynamic_feed_rounded,       AnalysisColors.accentPrimary,      () => _nav(context, CategoryBuilderScreen())),
      _FItem('Search',      Icons.manage_search_rounded,      AnalysisColors.accentPurple,       () => _nav(context, SearchScreen())),
    ];

    return items.asMap().entries.map((e) {
      final i = e.key; final item = e.value;
      return GestureDetector(
        onTap: () {
          HapticSystem.lightTap();
          item.onTap();
        },
        child: Animate(
          child: GlassCard(
            borderRadius: SpacingTokens.r4,
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [item.color.withOpacity(0.14), AnalysisColors.layer2.withOpacity(0.6)],
            ),
            border: Border.all(color: item.color.withOpacity(0.25), width: 0.5),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Container(padding: EdgeInsets.all(8), decoration: BoxDecoration(color: item.color.withOpacity(0.18), borderRadius: BorderRadius.circular(SpacingTokens.r3)), child: Icon(item.icon, color: item.color, size: 20)),
              Text(item.title, style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w600)),
            ]),
          ),
        ).fadeIn(duration: 500.ms, delay: (i * 60).ms)
         .scale(begin: const Offset(0.85, 0.85), end: const Offset(1, 1), curve: Curves.elasticOut),
      );
    }).toList();
  }

  void _nav(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}

class _FItem {
  final String title; final IconData icon; final Color color; final VoidCallback onTap;
  _FItem(this.title, this.icon, this.color, this.onTap);
}
