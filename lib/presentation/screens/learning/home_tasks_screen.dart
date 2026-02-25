import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class HomeTasksScreen extends StatelessWidget {
  const HomeTasksScreen({super.key});

  void _showAdd(BuildContext context) {
    final titleCtrl = TextEditingController();
    String category = 'Maintenance';
    DateTime dueDate = DateTime.now().add(const Duration(days: 7));
    final categories = ['Maintenance', 'Repair', 'Purchase', 'Cleaning', 'Garden', 'Other'];
    showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, ss) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('New Home Task', style: TextTokens.textTheme.titleLarge),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titleCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Task', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: category, dropdownColor: AnalysisColors.layer2,
            style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Category', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary))),
            onChanged: (v) => ss(() => category = v!),
            items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList()),
          ListTile(contentPadding: EdgeInsets.zero,
            title: Text('Due: ${dueDate.day}/${dueDate.month}/${dueDate.year}', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 14)),
            trailing: Icon(Icons.calendar_today_rounded, color: AnalysisColors.accentTertiary, size: 20),
            onTap: () async {
              final d = await showDatePicker(context: ctx, initialDate: dueDate, firstDate: DateTime.now(), lastDate: DateTime(2030));
              if (d != null) ss(() => dueDate = d);
            }),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentTertiary),
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              context.read<AppState>().saveHomeTask(HomeTask(id: const Uuid().v4(), title: titleCtrl.text.trim(), category: category, dueDate: dueDate));
              Navigator.pop(ctx);
            },
            child: const Text('Add')),
        ],
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(title: Text('Home Tasks', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.accentTertiary, icon: const Icon(Icons.add), label: const Text('Add Task'),
        onPressed: () => _showAdd(context)),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final tasks = state.homeTasks;
        if (tasks.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.home_repair_service_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('No home tasks yet', style: TextStyle(color: AnalysisColors.textSecondary)),
        ]));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: tasks.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final t = tasks[i];
            final overdue = !t.isCompleted && t.dueDate.isBefore(DateTime.now());
            return GlassCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: Row(children: [
              GestureDetector(
                onTap: () => state.toggleHomeTask(t),
                child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: t.isCompleted ? AnalysisColors.income : Colors.transparent,
                    border: Border.all(color: t.isCompleted ? AnalysisColors.income : AnalysisColors.textTertiary, width: 2),
                    shape: BoxShape.circle),
                  child: t.isCompleted ? const Icon(Icons.check, color: Colors.white, size: 16) : null)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.title, style: TextTokens.textTheme.titleMedium?.copyWith(
                  decoration: t.isCompleted ? TextDecoration.lineThrough : null,
                  color: t.isCompleted ? AnalysisColors.textTertiary : AnalysisColors.textPrimary)),
                Text('${t.category} • Due ${t.dueDate.day}/${t.dueDate.month}',
                  style: TextTokens.textTheme.bodySmall?.copyWith(color: overdue ? AnalysisColors.expense : AnalysisColors.textSecondary)),
              ])),
              IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20), onPressed: () => state.deleteHomeTask(t.id)),
            ]));
          },
        );
      }),
    );
  }
}
