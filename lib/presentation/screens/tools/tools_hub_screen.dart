import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../budget/budget_screen.dart';
import '../debt/debt_screen.dart';
import '../savings/savings_goal_screen.dart';
import '../bills/bill_reminder_screen.dart';
import '../search/search_screen.dart';
import '../trips/trip_screen.dart';
import '../analytics/analytics_screen.dart'; // Ensure this import is correct
import 'export_screen.dart';
import 'subscription_screen.dart';
import 'category_builder_screen.dart';
import '../recurring/recurring_manager_screen.dart';
import '../wealth/wealth_dashboard_screen.dart';
import '../wealth/investment_manager_screen.dart';
import '../wealth/fire_calculator_screen.dart';
import '../health/health_dashboard_screen.dart';
import '../mind/mindfulness_hub_screen.dart';
import '../productivity/productivity_hub_screen.dart';
import '../learning/learning_hub_screen.dart';
import '../travel/travel_expansion_screen.dart';
import '../vault/document_vault_screen.dart';
import '../shopping/shopping_intelligence_screen.dart';
import '../ai_reporting/ai_reporting_screen.dart';
import '../ecosystem/ecosystem_screen.dart';

class ToolsHubScreen extends StatelessWidget {
  const ToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AnalysisColors.layer0,
            title: Text('Tools', style: TextTokens.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            floating: true,
            pinned: true,
            centerTitle: false,
            expandedHeight: 100,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AnalysisColors.layer0, AnalysisColors.accentPurple.withOpacity(0.05)],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.all(SpacingTokens.p4),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSectionTitle('Wealth Management'),
                SizedBox(height: SpacingTokens.p3),
                _buildGrid(context, [
                  _ToolItem(
                    title: 'Budgets',
                    icon: Icons.pie_chart_rounded,
                    color: AnalysisColors.accentPurple,
                    onTap: () => _nav(context, BudgetScreen()),
                  ),
                  _ToolItem(
                    title: 'Debts',
                    icon: Icons.handshake_rounded,
                    color: AnalysisColors.expense,
                    onTap: () => _nav(context, DebtScreen()),
                  ),
                  _ToolItem(
                    title: 'Savings',
                    icon: Icons.savings_rounded,
                    color: AnalysisColors.income,
                    onTap: () => _nav(context, SavingsGoalScreen()),
                  ),
                  _ToolItem(
                    title: 'Bills',
                    icon: Icons.receipt_long_rounded,
                    color: AnalysisColors.accentTertiary,
                    onTap: () => _nav(context, BillReminderScreen()),
                  ),
                  _ToolItem(
                    title: 'Subscriptions',
                    icon: Icons.autorenew_rounded,
                    color: AnalysisColors.expenseDim,
                    onTap: () => _nav(context, SubscriptionScreen()),
                  ),
                  _ToolItem(
                    title: 'Recurring',
                    icon: Icons.repeat_rounded,
                    color: AnalysisColors.accentPrimary,
                    onTap: () => _nav(context, RecurringManagerScreen()),
                  ),
                ]),
                SizedBox(height: SpacingTokens.p6),
                _buildSectionTitle('Life OS Pillars'),
                SizedBox(height: SpacingTokens.p3),
                _buildGrid(context, [
                  _ToolItem(
                    title: 'Health',
                    icon: Icons.monitor_heart_rounded,
                    color: AnalysisColors.accentSecondary,
                    onTap: () => _nav(context, const HealthDashboardScreen()),
                  ),
                  _ToolItem(
                    title: 'Sleep & Mind',
                    icon: Icons.psychology_rounded,
                    color: AnalysisColors.catFood,
                    onTap: () => _nav(context, const MindfulnessHubScreen()),
                  ),
                  _ToolItem(
                    title: 'Productivity',
                    icon: Icons.access_time_filled_rounded,
                    color: AnalysisColors.income,
                    onTap: () => _nav(context, const ProductivityHubScreen()),
                  ),
                ]),
                SizedBox(height: SpacingTokens.p6),
                _buildSectionTitle('Wealth & Net Worth'),
                SizedBox(height: SpacingTokens.p3),
                _buildGrid(context, [
                  _ToolItem(
                    title: 'Dashboard',
                    icon: Icons.account_balance_rounded,
                    color: AnalysisColors.accentPrimary,
                    onTap: () => _nav(context, const WealthDashboardScreen()),
                  ),
                  _ToolItem(
                    title: 'Investments',
                    icon: Icons.trending_up_rounded,
                    color: AnalysisColors.income,
                    onTap: () => _nav(context, const InvestmentManagerScreen()),
                  ),
                  _ToolItem(
                    title: 'FIRE Calc',
                    icon: Icons.local_fire_department_rounded,
                    color: AnalysisColors.expense,
                    onTap: () => _nav(context, const FireCalculatorScreen()),
                  ),
                ]),
                SizedBox(height: SpacingTokens.p6),
                _buildSectionTitle('Customization'),
                SizedBox(height: SpacingTokens.p3),
                _buildGrid(context, [
                  _ToolItem(
                    title: 'Categories',
                    icon: Icons.dynamic_feed_rounded,
                    color: AnalysisColors.accentPrimary,
                    onTap: () => _nav(context, CategoryBuilderScreen()),
                  ),
                ]),
                SizedBox(height: SpacingTokens.p6),
                _buildSectionTitle('Life & Context'),
                SizedBox(height: SpacingTokens.p3),
                _buildGrid(context, [
                  _ToolItem(
                    title: 'Trip Mode',
                    icon: Icons.flight_takeoff_rounded,
                    color: AnalysisColors.accentSecondary,
                    onTap: () => _nav(context, TripScreen()),
                  ),
                  _ToolItem(
                    title: 'Analytics',
                    icon: Icons.bar_chart_rounded,
                    color: AnalysisColors.catEntertainment,
                    onTap: () => _nav(context, AnalyticsScreen()),
                  ),
                  _ToolItem(
                    title: 'Search',
                    icon: Icons.manage_search_rounded,
                    color: AnalysisColors.accentPrimary,
                    onTap: () => _nav(context, SearchScreen()),
                  ),
                  _ToolItem(
                    title: 'Export Data',
                    icon: Icons.download_rounded,
                    color: AnalysisColors.accentSecondaryDim,
                    onTap: () => _nav(context, ExportScreen()),
                  ),
                ]),
                SizedBox(height: SpacingTokens.p6),
                _buildSectionTitle('Knowledge & Home'),
                SizedBox(height: SpacingTokens.p3),
                _buildGrid(context, [
                  _ToolItem(
                    title: 'Learning',
                    icon: Icons.school_rounded,
                    color: AnalysisColors.accentPrimary,
                    onTap: () => _nav(context, const LearningHubScreen()),
                  ),
                  _ToolItem(
                    title: 'Travel+',
                    icon: Icons.flight_rounded,
                    color: AnalysisColors.income,
                    onTap: () => _nav(context, const TravelExpansionScreen()),
                  ),
                  _ToolItem(
                    title: 'Documents',
                    icon: Icons.lock_rounded,
                    color: AnalysisColors.accentTertiary,
                    onTap: () => _nav(context, const DocumentVaultScreen()),
                  ),
                  _ToolItem(
                    title: 'Shopping',
                    icon: Icons.shopping_bag_rounded,
                    color: AnalysisColors.expenseDim,
                    onTap: () => _nav(context, const ShoppingIntelligenceScreen()),
                  ),
                  _ToolItem(
                    title: 'AI Reports',
                    icon: Icons.insights_rounded,
                    color: AnalysisColors.catFood,
                    onTap: () => _nav(context, const AIReportingScreen()),
                  ),
                  _ToolItem(
                    title: 'Ecosystem',
                    icon: Icons.widgets_rounded,
                    color: AnalysisColors.accentSecondary,
                    onTap: () => _nav(context, const EcosystemScreen()),
                  ),
                ]),
              ]),
            ),
          ),
          SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextTokens.textTheme.labelMedium?.copyWith(
        color: AnalysisColors.textTertiary,
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildGrid(BuildContext context, List<_ToolItem> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.4,
        crossAxisSpacing: SpacingTokens.p3,
        mainAxisSpacing: SpacingTokens.p3,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return GestureDetector(
          onTap: item.onTap,
          child: GlassCard(
            borderRadius: SpacingTokens.r4,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                item.color.withOpacity(0.15),
                AnalysisColors.layer2.withOpacity(0.5),
              ],
            ),
            border: Border.all(color: item.color.withOpacity(0.3), width: 0.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(SpacingTokens.r3),
                  ),
                  child: Icon(item.icon, color: item.color, size: 24),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.title,
                      style: TextTokens.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AnalysisColors.textPrimary,
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded, size: 16, color: AnalysisColors.textTertiary),
                  ],
                ),
              ],
            ),
          ),
        )
        .animate()
        .fade(duration: 400.ms, delay: (index * 50).ms)
        .scale(begin: Offset(0.9, 0.9), end: Offset(1, 1), curve: Curves.easeOut);
      },
    );
  }

  void _nav(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _ToolItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _ToolItem({required this.title, required this.icon, required this.color, required this.onTap});
}
