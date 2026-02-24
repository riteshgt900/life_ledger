import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import 'fitness_tracker_screen.dart';
import 'nutrition_tracker_screen.dart';

class HealthDashboardScreen extends StatefulWidget {
  const HealthDashboardScreen({super.key});

  @override
  State<HealthDashboardScreen> createState() => _HealthDashboardScreenState();
}

class _HealthDashboardScreenState extends State<HealthDashboardScreen> {
  void _addWater(BuildContext context, int amount) {
    Provider.of<AppState>(context, listen: false).addWaterIntake(amount);
  }

  void _showWeightDialog(BuildContext context) {
    final state = Provider.of<AppState>(context, listen: false);
    final currentWeight = state.todayHealthMetric?.weight;
    final controller = TextEditingController(text: currentWeight?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Update Weight', style: TextTokens.textTheme.titleMedium),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'Weight in kg/lbs',
            filled: true,
            fillColor: AnalysisColors.layer2,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentPrimary),
            onPressed: () {
              final val = double.tryParse(controller.text);
              if (val != null) {
                state.saveHealthMetric(weight: val);
              }
              Navigator.pop(context);
            },
            child: Text('Save', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textInverse)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Health & Fitness', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          final water = state.todayHealthMetric?.waterIntake ?? 0;
          final weight = state.todayHealthMetric?.weight;
          
          final fitnessLogs = state.todayFitnessLogs;
          final activeCals = fitnessLogs.fold<int>(0, (sum, log) => sum + (log.caloriesBurned ?? 0));
          final activeMins = fitnessLogs.fold<int>(0, (sum, log) => sum + log.durationMins);

          final nutrition = state.todayNutritionLogs;
          final caloriesIn = nutrition.fold<int>(0, (sum, log) => sum + log.calories);

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(SpacingTokens.p4),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildTopMetrics(context, water, weight),
                    const SizedBox(height: SpacingTokens.p5),
                    
                    Text('Today\'s Overview', style: TextTokens.textTheme.titleLarge),
                    const SizedBox(height: SpacingTokens.p4),

                    _buildOverviewCard(
                      context,
                      title: 'Nutrition',
                      icon: Icons.restaurant_menu_rounded,
                      color: AnalysisColors.income,
                      value: '$caloriesIn kcal consumed',
                      subtitle: '${nutrition.length} meals logged',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NutritionTrackerScreen())),
                    ),
                    const SizedBox(height: SpacingTokens.p3),
                    _buildOverviewCard(
                      context,
                      title: 'Fitness',
                      icon: Icons.fitness_center_rounded,
                      color: AnalysisColors.accentTertiary,
                      value: '$activeCals kcal burned',
                      subtitle: '$activeMins active minutes',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FitnessTrackerScreen())),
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

  Widget _buildTopMetrics(BuildContext context, int water, double? weight) {
    return Row(
      children: [
        Expanded(
          child: GlassCard(
            padding: const EdgeInsets.all(SpacingTokens.p4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Water Intake', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
                    Icon(Icons.water_drop_rounded, color: AnalysisColors.accentSecondary, size: 20),
                  ],
                ),
                const SizedBox(height: SpacingTokens.p2),
                Text('${water}ml', style: TextTokens.textTheme.headlineMedium),
                const SizedBox(height: SpacingTokens.p2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _waterButton(context, '+250', () => _addWater(context, 250)),
                    _waterButton(context, '+500', () => _addWater(context, 500)),
                  ],
                )
              ],
            ),
          ),
        ),
        const SizedBox(width: SpacingTokens.p3),
        Expanded(
          child: GestureDetector(
            onTap: () => _showWeightDialog(context),
            child: GlassCard(
              padding: const EdgeInsets.all(SpacingTokens.p4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Body Weight', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
                      Icon(Icons.monitor_weight_rounded, color: AnalysisColors.accentPrimary, size: 20),
                    ],
                  ),
                  const SizedBox(height: SpacingTokens.p2),
                  Text(weight != null ? '${weight.toStringAsFixed(1)}' : '--', style: TextTokens.textTheme.headlineMedium),
                  const SizedBox(height: SpacingTokens.p2),
                  Text('Tap to update', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textTertiary)),
                  const SizedBox(height: 12), // match water button height visually
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _waterButton(BuildContext context, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AnalysisColors.accentSecondary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AnalysisColors.accentSecondary.withOpacity(0.3)),
        ),
        child: Text(label, style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.accentSecondary, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildOverviewCard(BuildContext context, {required String title, required IconData icon, required Color color, required String value, required String subtitle, required VoidCallback onTap}) {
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
                  Text(value, style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textPrimary)),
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
