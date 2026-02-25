import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class LearningLogScreen extends StatelessWidget {
  const LearningLogScreen({super.key});

  void _showAdd(BuildContext context) {
    final topicCtrl = TextEditingController();
    final minsCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AnalysisColors.layer1,
      title: Text('Log Learning', style: TextTokens.textTheme.titleLarge),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        _field(topicCtrl, 'Topic / Course / Book'),
        const SizedBox(height: 10),
        _field(minsCtrl, 'Duration (minutes)', isNum: true),
        const SizedBox(height: 10),
        _field(notesCtrl, 'Notes (optional)'),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentPrimary),
          onPressed: () {
            if (topicCtrl.text.trim().isEmpty) return;
            context.read<AppState>().saveLearningLog(LearningLog(
              id: const Uuid().v4(), date: DateTime.now(),
              topic: topicCtrl.text.trim(),
              durationMins: int.tryParse(minsCtrl.text) ?? 0,
              notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
            ));
            Navigator.pop(ctx);
          },
          child: const Text('Save'),
        ),
      ],
    ));
  }

  Widget _field(TextEditingController ctrl, String label, {bool isNum = false}) => TextField(
    controller: ctrl,
    keyboardType: isNum ? TextInputType.number : TextInputType.text,
    style: TextStyle(color: AnalysisColors.textPrimary),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: AnalysisColors.textSecondary),
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(title: Text('Learning Log', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.accentPrimary, icon: const Icon(Icons.add), label: const Text('Log Session'),
        onPressed: () => _showAdd(context),
      ),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final logs = state.learningLogs;
        if (logs.isEmpty) return _empty('No learning sessions logged yet', Icons.school_rounded);
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: logs.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final l = logs[i];
            return GlassCard(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AnalysisColors.accentPrimary.withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(Icons.school_rounded, color: AnalysisColors.accentPrimary, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.topic, style: TextTokens.textTheme.titleMedium),
                Text('${l.durationMins} min • ${l.date.day}/${l.date.month}/${l.date.year}', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                if (l.notes != null) Text(l.notes!, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textTertiary)),
              ])),
              IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20), onPressed: () => state.deleteLearningLog(l.id)),
            ]));
          },
        );
      }),
    );
  }

  Widget _empty(String msg, IconData icon) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(icon, size: 64, color: AnalysisColors.textTertiary),
    const SizedBox(height: 16),
    Text(msg, style: TextStyle(color: AnalysisColors.textSecondary)),
  ]));
}
