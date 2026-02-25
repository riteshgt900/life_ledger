import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class CareerEventsScreen extends StatelessWidget {
  const CareerEventsScreen({super.key});

  static const _types = ['Promotion', 'Interview', 'Achievement', 'New Job', 'Salary Hike', 'Training', 'Conference', 'Other'];

  void _showAdd(BuildContext context) {
    final titleCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String type = 'Achievement';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Log Career Event', style: TextTokens.textTheme.titleLarge),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titleCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Event Title', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: type, dropdownColor: AnalysisColors.layer2,
            style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Type', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary))),
            onChanged: (v) => ss(() => type = v!),
            items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList()),
          const SizedBox(height: 12),
          TextField(controller: notesCtrl, maxLines: 2, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Notes (optional)', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.income),
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              context.read<AppState>().saveCareerEvent(CareerEvent(
                id: const Uuid().v4(), date: DateTime.now(),
                title: titleCtrl.text.trim(), type: type,
                notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
              ));
              Navigator.pop(ctx);
            },
            child: const Text('Save')),
        ],
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(title: Text('Career Timeline', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.income, icon: const Icon(Icons.add), label: const Text('Log Event'),
        onPressed: () => _showAdd(context)),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final events = state.careerEvents;
        if (events.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.work_history_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('No career events yet', style: TextStyle(color: AnalysisColors.textSecondary)),
        ]));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: events.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final e = events[i];
            return GlassCard(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AnalysisColors.income.withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(Icons.work_history_rounded, color: AnalysisColors.income, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.title, style: TextTokens.textTheme.titleMedium),
                Text('${e.type} • ${e.date.day}/${e.date.month}/${e.date.year}',
                  style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                if (e.notes != null) Text(e.notes!, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textTertiary)),
              ])),
              IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20), onPressed: () => state.deleteCareerEvent(e.id)),
            ]));
          },
        );
      }),
    );
  }
}
