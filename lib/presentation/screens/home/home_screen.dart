import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/components/glass_card.dart';
import '../../../core/components/timeline_event_card.dart';
import '../../../domain/entities/entities.dart'; // Ensure Money class is available or format manually
import '../search/search_screen.dart';
import '../ai/ai_chat_screen.dart';
import '../timeline/timeline_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (state.isLoading) {
          return const Scaffold(
            backgroundColor: AnalysisColors.layer0,
            body: Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary)),
          );
        }

        return Scaffold(
          backgroundColor: AnalysisColors.layer0,
          body: CustomScrollView(
            slivers: [
              _buildAppBar(context),
              SliverToBoxAdapter(
                child: _buildHeroCard(context, state)
                    .animate()
                    .fade(duration: 600.ms)
                    .slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
              ),
              SliverToBoxAdapter(
                child: _buildQuickStats(context, state)
                    .animate()
                    .fade(delay: 200.ms, duration: 600.ms)
                    .slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad),
              ),
              SliverToBoxAdapter(
                child: _buildSectionHeader(
                  context, 
                  "Recent Activity",
                  onSeeAllTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TimelineScreen()),
                    );
                  },
                )
                    .animate()
                    .fade(delay: 300.ms),
              ),
              _buildRecentEvents(context, state),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      backgroundColor: AnalysisColors.layer0,
      floating: true,
      pinned: false,
      elevation: 0,
      expandedHeight: 80,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p4, vertical: SpacingTokens.p4),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: SpacingTokens.p3),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Life Ledger', style: TextTokens.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text('Your Story', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary)),
              ],
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.auto_awesome_rounded, color: AnalysisColors.accentPrimary),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AIChatScreen())),
            ),
            IconButton(
              icon: const Icon(Icons.search_rounded, color: AnalysisColors.textSecondary),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchScreen())),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, AppState state) {
    final netSavings = state.monthlySavings;
    final isPositive = netSavings >= 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p4, vertical: SpacingTokens.p2),
      child: GlassCard(
        gradient: AppTheme.cardGradient,
        borderRadius: SpacingTokens.r5,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                        icon: const Icon(Icons.chevron_left, color: AnalysisColors.textSecondary),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => state.goToPreviousMonth(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('MMMM yyyy').format(state.selectedDate).toUpperCase(),
                      style: TextTokens.textTheme.labelSmall?.copyWith(
                        color: AnalysisColors.textPrimary,
                        letterSpacing: 1.2
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                        icon: const Icon(Icons.chevron_right, color: AnalysisColors.textSecondary),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                           if (state.selectedDate.isBefore(DateTime(DateTime.now().year, DateTime.now().month, 1))) {
                              state.goToNextMonth();
                           }
                        }
                    ),
                  ],
                ),
                Icon(Icons.trending_up, color: AnalysisColors.accentSecondary, size: 16),
              ],
            ),
            const SizedBox(height: SpacingTokens.p2),
            Text(
              NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(netSavings),
              style: TextTokens.amountXL.copyWith(
                color: isPositive ? AnalysisColors.accentSecondary : AnalysisColors.expense, // Changed from textInverse
                fontSize: 40,
              ),
            ),
            const SizedBox(height: SpacingTokens.p4),
            Row(
              children: [
                _buildHeroStat('Income', state.monthlyIncome, AnalysisColors.income, Icons.arrow_downward),
                Container(
                  height: 30, 
                  width: 1, 
                  color: Colors.white.withOpacity(0.1),
                  margin: const EdgeInsets.symmetric(horizontal: SpacingTokens.p4),
                ),
                _buildHeroStat('Expense', state.monthlyExpense, AnalysisColors.expense, Icons.arrow_upward),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroStat(String label, double amount, Color color, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: color.withOpacity(0.8)),
            const SizedBox(width: 4),
            Text(label, style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textSecondary)), // Changed from textTertiary
          ],
        ),
        const SizedBox(height: 2),
        Text(
          NumberFormat.compactSimpleCurrency(locale: 'en_IN').format(amount),
          style: TextTokens.amountS.copyWith(color: AnalysisColors.textPrimary), // Changed from textInverse
        ),
      ],
    );
  }

  Widget _buildQuickStats(BuildContext context, AppState state) {
    final eventCount = state.todayEvents.length;
    final budgetUsed = state.monthlyIncome > 0 
        ? (state.monthlyExpense / state.monthlyIncome) 
        : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p4, vertical: SpacingTokens.p2),
      child: Row(
        children: [
          Expanded(
            child: GlassCard(
              backgroundColor: AnalysisColors.layer2,
              hasBorder: true,
              child: Row(
                children: [
                  CircularProgressIndicator(
                    value: budgetUsed.clamp(0.0, 1.0),
                    strokeWidth: 4,
                    backgroundColor: AnalysisColors.layer4,
                    color: AnalysisColors.accentTertiary, // Orange
                  ),
                  const SizedBox(width: SpacingTokens.p3),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Budget', style: TextTokens.textTheme.labelSmall),
                      Text('${(budgetUsed * 100).toStringAsFixed(0)}% Used', style: TextTokens.textTheme.titleSmall),
                    ],
                  )
                ],
              ),
            ),
          ),
          const SizedBox(width: SpacingTokens.p3),
          Expanded(
            child: GlassCard(
              backgroundColor: AnalysisColors.layer2,
              hasBorder: true,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AnalysisColors.accentSecondary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.today, size: 16, color: AnalysisColors.accentSecondary),
                  ),
                  const SizedBox(width: SpacingTokens.p3),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Today', style: TextTokens.textTheme.labelSmall),
                      Text('$eventCount Events', style: TextTokens.textTheme.titleSmall),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, {VoidCallback? onSeeAllTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(SpacingTokens.p6, SpacingTokens.p4, SpacingTokens.p6, SpacingTokens.p2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textPrimary)),
          if (onSeeAllTap != null)
            GestureDetector(
              onTap: onSeeAllTap,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  'See All', 
                  style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.accentPrimary),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentEvents(BuildContext context, AppState state) {
    final recentEvents = state.allEvents.take(5).toList();

    if (recentEvents.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text('No recent activity', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final event = recentEvents[index];
          return TimelineEventCard(
            event: event,
            onTap: () {
               // Navigate to detail?
            },
            onDelete: () => state.deleteEvent(event.id),
          )
          .animate()
          .fade(delay: (400 + index * 50).ms, duration: 500.ms)
          .slideX(begin: 0.1, end: 0, curve: Curves.easeOutQuad);
        },
        childCount: recentEvents.length,
      ),
    );
  }
}
