import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class ReturnTrackerScreen extends StatelessWidget {
  const ReturnTrackerScreen({super.key});

  void _showAdd(BuildContext context) {
    final itemCtrl = TextEditingController();
    final storeCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    DateTime purchaseDate = DateTime.now();
    DateTime deadline = DateTime.now().add(const Duration(days: 30));
    showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, ss) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Track Return', style: TextTokens.textTheme.titleLarge),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          _f(itemCtrl, 'Item Name'), const SizedBox(height: 10),
          _f(storeCtrl, 'Store'), const SizedBox(height: 10),
          _f(amtCtrl, 'Amount', isNum: true), const SizedBox(height: 10),
          ListTile(contentPadding: EdgeInsets.zero,
            title: Text('Return Deadline: ${deadline.day}/${deadline.month}/${deadline.year}',
              style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13)),
            trailing: Icon(Icons.calendar_today_rounded, color: AnalysisColors.accentTertiary, size: 18),
            onTap: () async {
              final d = await showDatePicker(context: ctx, initialDate: deadline, firstDate: DateTime.now(), lastDate: DateTime(2030));
              if (d != null) ss(() => deadline = d);
            }),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentTertiary),
            onPressed: () {
              if (itemCtrl.text.trim().isEmpty || storeCtrl.text.trim().isEmpty) return;
              context.read<AppState>().saveReturnTracker(ReturnTracker(
                id: const Uuid().v4(), itemName: itemCtrl.text.trim(), storeName: storeCtrl.text.trim(),
                amount: double.tryParse(amtCtrl.text) ?? 0.0,
                purchaseDate: purchaseDate, returnDeadline: deadline,
              ));
              Navigator.pop(ctx);
            },
            child: const Text('Save')),
        ],
      ),
    ));
  }

  Widget _f(TextEditingController c, String l, {bool isNum = false}) => TextField(
    controller: c, keyboardType: isNum ? TextInputType.number : TextInputType.text,
    style: TextStyle(color: AnalysisColors.textPrimary),
    decoration: InputDecoration(labelText: l, labelStyle: TextStyle(color: AnalysisColors.textSecondary),
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary))));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(title: Text('Return Tracker', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.accentTertiary, icon: const Icon(Icons.add), label: const Text('Track Return'),
        onPressed: () => _showAdd(context)),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final items = state.returnTrackers;
        if (items.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.assignment_return_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('No returns being tracked', style: TextStyle(color: AnalysisColors.textSecondary)),
        ]));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final r = items[i];
            final daysLeft = r.returnDeadline.difference(DateTime.now()).inDays;
            final isUrgent = daysLeft <= 3 && !r.isReturned;
            return GlassCard(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: (isUrgent ? AnalysisColors.expense : AnalysisColors.accentTertiary).withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(Icons.assignment_return_rounded, color: isUrgent ? AnalysisColors.expense : AnalysisColors.accentTertiary, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.itemName, style: TextTokens.textTheme.titleMedium),
                Text('${r.storeName} • ₹${r.amount.toStringAsFixed(0)}',
                  style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                Text(r.isReturned ? 'Returned ✓' : (daysLeft < 0 ? 'Deadline passed!' : '$daysLeft days left'),
                  style: TextTokens.textTheme.bodySmall?.copyWith(
                    color: r.isReturned ? AnalysisColors.income : (isUrgent ? AnalysisColors.expense : AnalysisColors.textTertiary))),
              ])),
              IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20), onPressed: () => state.deleteReturnTracker(r.id)),
            ]));
          },
        );
      }),
    );
  }
}
