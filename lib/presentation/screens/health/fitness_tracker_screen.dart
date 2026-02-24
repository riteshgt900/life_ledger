import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class FitnessTrackerScreen extends StatefulWidget {
  const FitnessTrackerScreen({super.key});

  @override
  State<FitnessTrackerScreen> createState() => _FitnessTrackerScreenState();
}

class _FitnessTrackerScreenState extends State<FitnessTrackerScreen> {

  void _showAddWorkoutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _AddWorkoutSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Fitness Logs', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          final logs = state.todayFitnessLogs;
          if (logs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.fitness_center_rounded, size: 64, color: AnalysisColors.textSecondary),
                  const SizedBox(height: SpacingTokens.p4),
                  Text('No workouts logged today.', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(SpacingTokens.p4),
            itemCount: logs.length,
            separatorBuilder: (context, index) => const SizedBox(height: SpacingTokens.p3),
            itemBuilder: (context, index) {
              final log = logs[index];
              return GlassCard(
                padding: const EdgeInsets.all(SpacingTokens.p4),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AnalysisColors.accentTertiary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.directions_run_rounded, color: AnalysisColors.accentTertiary),
                    ),
                    const SizedBox(width: SpacingTokens.p4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(log.activityType, style: TextTokens.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text('${log.durationMins} mins • ${log.caloriesBurned ?? 0} kcal', style: TextTokens.textTheme.bodyMedium),
                          if (log.notes != null && log.notes!.isNotEmpty)
                            Text(log.notes!, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim),
                      onPressed: () => state.deleteFitnessLog(log.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddWorkoutSheet(context),
        backgroundColor: AnalysisColors.accentPrimary,
        icon: Icon(Icons.add, color: AnalysisColors.textInverse),
        label: Text('Log Workout', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textInverse)),
      ),
    );
  }
}

class _AddWorkoutSheet extends StatefulWidget {
  const _AddWorkoutSheet();

  @override
  State<_AddWorkoutSheet> createState() => _AddWorkoutSheetState();
}

class _AddWorkoutSheetState extends State<_AddWorkoutSheet> {
  final _activityController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _notesController = TextEditingController();

  void _save() {
    final activity = _activityController.text.trim();
    final duration = int.tryParse(_durationController.text) ?? 0;
    if (activity.isEmpty || duration <= 0) return;

    final calories = int.tryParse(_caloriesController.text);
    final log = FitnessLog(
      id: const Uuid().v4(),
      date: DateTime.now(),
      activityType: activity,
      durationMins: duration,
      caloriesBurned: calories,
      notes: _notesController.text.trim(),
    );

    Provider.of<AppState>(context, listen: false).saveFitnessLog(log);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        decoration: BoxDecoration(
          color: AnalysisColors.layer1,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AnalysisColors.borderDefault, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: SpacingTokens.p4),
            Text('Log Workout', style: TextTokens.textTheme.titleLarge),
            const SizedBox(height: SpacingTokens.p4),
            _buildField('Activity Type (e.g. Running, Yoga)', _activityController, icon: Icons.sports),
            const SizedBox(height: SpacingTokens.p3),
            Row(
              children: [
                Expanded(child: _buildField('Duration (mins)', _durationController, icon: Icons.timer, isNumber: true)),
                const SizedBox(width: SpacingTokens.p3),
                Expanded(child: _buildField('Calories', _caloriesController, icon: Icons.local_fire_department, isNumber: true)),
              ],
            ),
            const SizedBox(height: SpacingTokens.p3),
            _buildField('Notes (Optional)', _notesController, icon: Icons.notes),
            const SizedBox(height: SpacingTokens.p6),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AnalysisColors.accentPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _save,
                child: Text('Save Workout', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textInverse)),
              ),
            ),
            const SizedBox(height: SpacingTokens.p4),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String hint, TextEditingController controller, {required IconData icon, bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextTokens.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary),
        prefixIcon: Icon(icon, color: AnalysisColors.textSecondary, size: 20),
        filled: true,
        fillColor: AnalysisColors.layer2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}
