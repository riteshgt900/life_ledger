import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class TimeTrackerScreen extends StatefulWidget {
  const TimeTrackerScreen({super.key});
  @override
  State<TimeTrackerScreen> createState() => _TimeTrackerScreenState();
}

class _TimeTrackerScreenState extends State<TimeTrackerScreen> {
  final _activityCtrl = TextEditingController();
  String _category = 'Work';
  final _categories = ['Work', 'Study', 'Exercise', 'Creative', 'Personal', 'Other'];

  void _showAddLogDialog() {
    _activityCtrl.clear();
    final durationCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AnalysisColors.layer1,
          title: Text('Log Time', style: TextTokens.textTheme.titleLarge),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: _activityCtrl,
              style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Activity',
                labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: durationCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Duration (minutes)',
                labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              dropdownColor: AnalysisColors.layer2,
              style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Category',
                labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)),
              ),
              onChanged: (v) => setState(() => _category = v!),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.income),
              onPressed: () {
                final name = _activityCtrl.text.trim();
                final mins = int.tryParse(durationCtrl.text.trim()) ?? 0;
                if (name.isEmpty || mins <= 0) return;
                context.read<AppState>().saveTimeLog(TimeLog(
                  id: const Uuid().v4(),
                  date: DateTime.now(),
                  activityName: name,
                  category: _category,
                  durationMins: mins,
                ));
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _activityCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Time Tracker', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.income,
        icon: const Icon(Icons.add),
        label: const Text('Log Time'),
        onPressed: _showAddLogDialog,
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final logs = state.todayTimeLogs;
          final totalMins = logs.fold<int>(0, (sum, l) => sum + l.durationMins);
          return Column(children: [
            Padding(
              padding: const EdgeInsets.all(SpacingTokens.p4),
              child: GlassCard(
                padding: const EdgeInsets.all(SpacingTokens.p4),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  _statBox('Sessions', '${logs.length}', Icons.timer_rounded, AnalysisColors.accentPrimary),
                  _statBox('Total Time', '${totalMins ~/ 60}h ${totalMins % 60}m', Icons.hourglass_bottom_rounded, AnalysisColors.income),
                ]),
              ),
            ),
            if (logs.isEmpty)
              Expanded(child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.hourglass_empty_rounded, size: 64, color: AnalysisColors.textTertiary),
                const SizedBox(height: 16),
                Text('No sessions logged today', style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textSecondary)),
              ])))
            else
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(SpacingTokens.p4, 0, SpacingTokens.p4, 120),
                  itemCount: logs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: SpacingTokens.p3),
                  itemBuilder: (ctx, i) {
                    final log = logs[i];
                    return GlassCard(
                      padding: const EdgeInsets.all(SpacingTokens.p4),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AnalysisColors.income.withOpacity(0.15), shape: BoxShape.circle),
                          child: Icon(Icons.timer_rounded, color: AnalysisColors.income, size: 22),
                        ),
                        const SizedBox(width: SpacingTokens.p3),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(log.activityName, style: TextTokens.textTheme.titleMedium),
                          Text('${log.category} • ${log.durationMins} min', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                        ])),
                        IconButton(
                          icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20),
                          onPressed: () => state.deleteTimeLog(log.id),
                        ),
                      ]),
                    );
                  },
                ),
              ),
          ]);
        },
      ),
    );
  }

  Widget _statBox(String label, String value, IconData icon, Color color) {
    return Column(children: [
      Icon(icon, color: color, size: 24),
      const SizedBox(height: 4),
      Text(value, style: TextTokens.textTheme.titleMedium?.copyWith(color: color)),
      Text(label, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
    ]);
  }
}
