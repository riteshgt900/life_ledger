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

  // ── Water Intake ─────────────────────────────────────────────────────────────
  void _addWater(BuildContext context, int amount) {
    Provider.of<AppState>(context, listen: false).addWaterIntake(amount);
    _showWaterSnackbar(context, '+${amount}ml added');
  }

  void _removeWater(BuildContext context, int amount) {
    final state = Provider.of<AppState>(context, listen: false);
    final current = state.todayHealthMetric?.waterIntake ?? 0;
    if (current == 0) return;
    final removed = amount.clamp(0, current);
    state.removeWaterIntake(removed);
    _showWaterSnackbar(context, '–${removed}ml removed');
  }

  void _showWaterSnackbar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AnalysisColors.accentSecondary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 100),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showCustomWaterDialog(BuildContext context) {
    final state = Provider.of<AppState>(context, listen: false);
    final current = state.todayHealthMetric?.waterIntake ?? 0;
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Set Water Intake', style: TextTokens.textTheme.titleMedium),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current: ${current}ml', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Enter amount in ml',
                hintStyle: TextStyle(color: AnalysisColors.textTertiary),
                suffixText: 'ml',
                filled: true,
                fillColor: AnalysisColors.layer2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Quick preset chips
            Wrap(spacing: 8, children: [
              for (final ml in [100, 150, 200, 250, 330, 500, 750, 1000])
                ActionChip(
                  label: Text('+${ml}ml', style: TextStyle(fontSize: 11)),
                  backgroundColor: AnalysisColors.accentSecondary.withOpacity(0.1),
                  side: BorderSide(color: AnalysisColors.accentSecondary.withOpacity(0.3)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    state.addWaterIntake(ml);
                    _showWaterSnackbar(context, '+${ml}ml added');
                  },
                ),
            ]),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentSecondary),
            onPressed: () {
              final val = int.tryParse(controller.text);
              if (val != null && val > 0) {
                state.addWaterIntake(val);
                _showWaterSnackbar(context, '+${val}ml added');
              }
              Navigator.pop(ctx);
            },
            child: Text('Add', style: TextStyle(color: Colors.white)),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(side: BorderSide(color: AnalysisColors.expense.withOpacity(0.5))),
            onPressed: () {
              final val = int.tryParse(controller.text);
              if (val != null && val > 0) {
                final current = state.todayHealthMetric?.waterIntake ?? 0;
                state.setWaterIntake(val.clamp(0, current > 0 ? 99999 : 0));
                _showWaterSnackbar(context, 'Set to ${val}ml');
              }
              Navigator.pop(ctx);
            },
            child: Text('Set Total', style: TextStyle(color: AnalysisColors.textSecondary)),
          ),
        ],
      ),
    );
  }

  // ── Weight ───────────────────────────────────────────────────────────────────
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
          style: TextStyle(color: AnalysisColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Weight in kg',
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
              if (val != null) state.saveHealthMetric(weight: val);
              Navigator.pop(context);
            },
            child: Text('Save', style: TextTokens.textTheme.bodyMedium?.copyWith(color: Colors.white)),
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
          final goal = 2500; // ml default goal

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
                    _buildWaterCard(context, water, goal),
                    const SizedBox(height: SpacingTokens.p3),
                    _buildWeightCard(context, weight),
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

  // ── Water Card ───────────────────────────────────────────────────────────────
  Widget _buildWaterCard(BuildContext context, int water, int goal) {
    final ratio = (water / goal).clamp(0.0, 1.0);
    final pct = (ratio * 100).toInt();

    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            Icon(Icons.water_drop_rounded, color: AnalysisColors.accentSecondary, size: 20),
            const SizedBox(width: 8),
            Text('Water Intake', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
          ]),
          Text('$pct% of ${goal}ml', style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary)),
        ]),
        const SizedBox(height: SpacingTokens.p3),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${water}ml', style: TextTokens.textTheme.headlineMedium?.copyWith(color: AnalysisColors.accentSecondary)),
          const Spacer(),
          // Hint text
          Text('Long-press any button for custom amount', style: TextStyle(fontSize: 9, color: AnalysisColors.textTertiary)),
        ]),
        const SizedBox(height: SpacingTokens.p2),
        // Progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: AnalysisColors.layer4,
            color: ratio >= 1.0 ? AnalysisColors.income : AnalysisColors.accentSecondary,
          ),
        ),
        const SizedBox(height: SpacingTokens.p3),
        // Control row: – 250 | – 500 | + 250 | + 500 | Custom
        Row(children: [
          _waterBtn('–250', AnalysisColors.expense, () => _removeWater(context, 250),
              longPressHint: 'Tap to remove 250ml'),
          const SizedBox(width: 6),
          _waterBtn('–500', AnalysisColors.expense, () => _removeWater(context, 500),
              longPressHint: 'Tap to remove 500ml'),
          const Spacer(),
          _waterBtn('+250', AnalysisColors.accentSecondary, () => _addWater(context, 250),
              longPressHint: 'Tap to add 250ml'),
          const SizedBox(width: 6),
          _waterBtn('+500', AnalysisColors.accentSecondary, () => _addWater(context, 500),
              longPressHint: 'Tap to add 500ml'),
          const SizedBox(width: 6),
          // Custom button
          Tooltip(
            message: 'Set custom amount',
            child: InkWell(
              onTap: () => _showCustomWaterDialog(context),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AnalysisColors.accentPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AnalysisColors.accentPrimary.withOpacity(0.3)),
                ),
                child: Icon(Icons.edit_rounded, size: 16, color: AnalysisColors.accentPrimary),
              ),
            ),
          ),
        ]),
        if (water >= goal)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('🎉 Daily goal reached!', style: TextStyle(fontSize: 12, color: AnalysisColors.income, fontWeight: FontWeight.w600)),
          ),
      ]),
    );
  }

  Widget _waterBtn(String label, Color color, VoidCallback onTap, {String? longPressHint}) {
    return Tooltip(
      message: longPressHint ?? label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(label, style: TextTokens.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  // ── Weight Card ──────────────────────────────────────────────────────────────
  Widget _buildWeightCard(BuildContext context, double? weight) {
    return GestureDetector(
      onTap: () => _showWeightDialog(context),
      child: GlassCard(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Row(children: [
          Icon(Icons.monitor_weight_rounded, color: AnalysisColors.accentPrimary, size: 20),
          const SizedBox(width: 10),
          Text('Body Weight', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
          const Spacer(),
          Text(weight != null ? '${weight.toStringAsFixed(1)} kg' : '--', style: TextTokens.textTheme.titleLarge?.copyWith(color: AnalysisColors.textPrimary)),
          const SizedBox(width: 8),
          Icon(Icons.edit_rounded, size: 16, color: AnalysisColors.textTertiary),
        ]),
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
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 28)),
            const SizedBox(width: SpacingTokens.p4),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextTokens.textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(value, style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textPrimary)),
              Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
            ])),
            Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
