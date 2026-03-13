import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/components/glass_card.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/utils/haptic_system.dart';
import '../health/health_dashboard_screen.dart';
import '../mind/mindfulness_hub_screen.dart';
import '../productivity/productivity_hub_screen.dart';
import '../learning/learning_hub_screen.dart';
import '../trips/trip_screen.dart';
import '../travel/travel_expansion_screen.dart';
import '../vault/document_vault_screen.dart';
import '../shopping/shopping_intelligence_screen.dart';
import '../ai_reporting/ai_reporting_screen.dart';
import '../ecosystem/ecosystem_screen.dart';

class LifeOSHubScreen extends StatelessWidget {
  const LifeOSHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          backgroundColor: AnalysisColors.layer0,
          body: CustomScrollView(
            slivers: [
              _buildAppBar(context, state),
              SliverToBoxAdapter(child: _buildWellnessBanner(context, state)),
              SliverToBoxAdapter(child: _buildSectionLabel('Body & Mind')),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: SpacingTokens.p4),
                sliver: SliverGrid(
                  delegate: SliverChildListDelegate(_buildBodyMindItems(context)),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.95, mainAxisSpacing: SpacingTokens.p3, crossAxisSpacing: SpacingTokens.p3),
                ),
              ),
              SliverToBoxAdapter(child: _buildSectionLabel('Growth & Context')),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: SpacingTokens.p4),
                sliver: SliverGrid(
                  delegate: SliverChildListDelegate(_buildGrowthItems(context)),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.95, mainAxisSpacing: SpacingTokens.p3, crossAxisSpacing: SpacingTokens.p3),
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
            Text('Life OS', style: TextTokens.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            Text('Your wellness & growth command center',
                style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary)),
          ],
        ),
      ),
    );
  }

  Widget _buildWellnessBanner(BuildContext context, AppState state) {
    final streak = state.currentStreak;
    final habitsDone = state.todayHabitCompletions.length;
    final habitsTotal = state.habits.length;
    final wellnessCard = Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p2, SpacingTokens.p4, 0),
      child: GlassCard(
        enableShimmer: true,
        gradient: LinearGradient(
          colors: [AnalysisColors.accentSecondary.withOpacity(0.18), AnalysisColors.accentPrimary.withOpacity(0.08)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        border: Border.all(color: AnalysisColors.accentSecondary.withOpacity(0.3), width: 0.5),
        child: Row(children: [
          _statPill(Icons.local_fire_department_rounded, '$streak', 'Day Streak'),
          SizedBox(width: SpacingTokens.p4),
          _statPill(Icons.check_circle_rounded, '$habitsDone/$habitsTotal', 'Today\'s Habits'),
          SizedBox(width: SpacingTokens.p4),
          _statPill(Icons.nightlight_round, state.todaySleepLog != null ? '${state.todaySleepLog!.durationMins ~/ 60}h' : '--', 'Sleep'),
        ]),
      ),
    );

    return Animate(child: wellnessCard).fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad);
  }

  Widget _statPill(IconData icon, String value, String label) {
    return Expanded(
      child: Column(children: [
        Icon(icon, color: AnalysisColors.textPrimary, size: 20),
        SizedBox(height: 2),
        Text(value, style: TextTokens.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        Text(label, style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary, fontSize: 10), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p5, SpacingTokens.p4, SpacingTokens.p3),
      child: Text(label.toUpperCase(), style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary, letterSpacing: 1.2)),
    );
  }

  List<Widget> _buildBodyMindItems(BuildContext context) {
    final items = [
      _LOItem('Health',       Icons.monitor_heart_rounded,  AnalysisColors.accentSecondary, () => _nav(context, const HealthDashboardScreen())),
      _LOItem('Sleep & Mind', Icons.psychology_rounded,      AnalysisColors.catFood,         () => _nav(context, const MindfulnessHubScreen())),
      _LOItem('Productivity', Icons.access_time_filled_rounded, AnalysisColors.income,       () => _nav(context, const ProductivityHubScreen())),
    ];
    return _toTiles(items, 0);
  }

  List<Widget> _buildGrowthItems(BuildContext context) {
    final items = [
      _LOItem('Learning',   Icons.school_rounded,           AnalysisColors.accentPrimary,   () => _nav(context, const LearningHubScreen())),
      _LOItem('Trip Mode',  Icons.flight_takeoff_rounded,   AnalysisColors.accentSecondary, () => _nav(context, TripScreen())),
      _LOItem('Travel+',    Icons.flight_rounded,           AnalysisColors.income,          () => _nav(context, const TravelExpansionScreen())),
      _LOItem('Documents',  Icons.lock_rounded,             AnalysisColors.accentTertiary,  () => _nav(context, const DocumentVaultScreen())),
      _LOItem('Shopping',   Icons.shopping_bag_rounded,     AnalysisColors.expenseDim,      () => _nav(context, const ShoppingIntelligenceScreen())),
      _LOItem('AI Reports', Icons.insights_rounded,         AnalysisColors.catFood,         () => _nav(context, const AIReportingScreen())),
      _LOItem('Ecosystem',  Icons.widgets_rounded,          AnalysisColors.accentSecondary.withOpacity(0.8), () => _nav(context, const EcosystemScreen())),
    ];
    return _toTiles(items, 3);
  }

  List<Widget> _toTiles(List<_LOItem> items, int startDelay) {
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
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [item.color.withOpacity(0.14), AnalysisColors.layer2.withOpacity(0.6)]),
            border: Border.all(color: item.color.withOpacity(0.25), width: 0.5),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Container(padding: EdgeInsets.all(8), decoration: BoxDecoration(color: item.color.withOpacity(0.18), borderRadius: BorderRadius.circular(SpacingTokens.r3)), child: Icon(item.icon, color: item.color, size: 20)),
              Text(item.title, style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w600)),
            ]),
          ),
        ).fadeIn(duration: 500.ms, delay: ((startDelay + i) * 60).ms)
         .scale(begin: const Offset(0.85, 0.85), end: const Offset(1, 1), curve: Curves.elasticOut),
      );
    }).toList();
  }

  void _nav(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}

class _LOItem {
  final String title; final IconData icon; final Color color; final VoidCallback onTap;
  _LOItem(this.title, this.icon, this.color, this.onTap);
}
