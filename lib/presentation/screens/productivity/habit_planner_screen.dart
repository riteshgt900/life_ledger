import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class HabitPlannerScreen extends StatelessWidget {
  const HabitPlannerScreen({super.key});

  void _showAddHabitDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    String frequency = 'daily';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AnalysisColors.layer1,
          title: Text('New Habit', style: TextTokens.textTheme.titleLarge),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                style: TextStyle(color: AnalysisColors.textPrimary),
                decoration: InputDecoration(
                  labelText: 'Habit Name',
                  labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Frequency: ', style: TextStyle(color: AnalysisColors.textSecondary)),
                  DropdownButton<String>(
                    value: frequency,
                    dropdownColor: AnalysisColors.layer2,
                    style: TextStyle(color: AnalysisColors.textPrimary),
                    onChanged: (v) => setState(() => frequency = v!),
                    items: const [
                      DropdownMenuItem(value: 'daily', child: Text('Daily')),
                      DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                    ],
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentPrimary),
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                context.read<AppState>().saveHabit(Habit(
                  id: const Uuid().v4(),
                  name: nameCtrl.text.trim(),
                  frequency: frequency,
                  startDate: DateTime.now(),
                  colorInt: AnalysisColors.accentPrimary.value,
                ));
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Habit Planner', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          tooltip: 'Go back',
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.accentPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
        onPressed: () => _showAddHabitDialog(context),
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final habits = state.habits;
          final completions = state.todayHabitCompletions;
          if (habits.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.repeat_rounded, size: 64, color: AnalysisColors.textTertiary),
                  const SizedBox(height: 16),
                  Text('No habits yet', style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textSecondary)),
                  const SizedBox(height: 8),
                  Text('Tap + Add Habit to start building good habits', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textTertiary)),
                ],
              ),
            );
          }
          final today = DateTime.now();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p4, SpacingTokens.p4, 120),
            itemCount: habits.length,
            separatorBuilder: (_, __) => const SizedBox(height: SpacingTokens.p3),
            itemBuilder: (ctx, i) {
              final habit = habits[i];
              final isDone = completions.any((c) => c.habitId == habit.id);
              final color = Color(habit.colorInt);
              return GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p4, vertical: SpacingTokens.p3),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
                    child: Icon(Icons.repeat_rounded, color: color, size: 22),
                  ),
                  const SizedBox(width: SpacingTokens.p4),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(habit.name, style: TextTokens.textTheme.titleMedium?.copyWith(
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone ? AnalysisColors.textTertiary : AnalysisColors.textPrimary,
                      )),
                      Text(habit.frequency, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                    ]),
                  ),
                  GestureDetector(
                    onTap: () => state.toggleHabitCompletion(habit.id, today),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 30, height: 30,
                      decoration: BoxDecoration(
                        color: isDone ? color : Colors.transparent,
                        border: Border.all(color: isDone ? color : AnalysisColors.textTertiary, width: 2),
                        shape: BoxShape.circle,
                      ),
                      child: isDone ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20),
                    tooltip: 'Delete habit',
                    onPressed: () => showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AnalysisColors.layer1,
                        title: Text('Delete Habit?', style: TextStyle(color: AnalysisColors.textPrimary)),
                        content: Text('Delete "${habit.name}"? All completion history will be lost.',
                            style: TextStyle(color: AnalysisColors.textSecondary)),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text('Cancel', style: TextStyle(color: AnalysisColors.textTertiary)),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.expense),
                            onPressed: () {
                              state.deleteHabit(habit.id);
                              Navigator.pop(ctx);
                            },
                            child: Text('Delete', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
