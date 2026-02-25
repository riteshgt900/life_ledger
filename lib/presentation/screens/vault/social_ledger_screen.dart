import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class SocialLedgerScreen extends StatelessWidget {
  const SocialLedgerScreen({super.key});

  static const _types = ['Favor Given', 'Favor Received', 'Informal Loan Given', 'Informal Loan Received', 'Other'];

  void _showAdd(BuildContext context) {
    final personCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    String type = 'Favor Given';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Log Social Entry', style: TextTokens.textTheme.titleLarge),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: personCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Person\'s Name', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(value: type, dropdownColor: AnalysisColors.layer2,
            style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Type', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary))),
            onChanged: (v) => ss(() => type = v!),
            items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t, overflow: TextOverflow.ellipsis))).toList()),
          const SizedBox(height: 10),
          TextField(controller: descCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Description', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
          const SizedBox(height: 10),
          TextField(controller: amtCtrl, keyboardType: TextInputType.number, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Amount (if loan)', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.income),
            onPressed: () {
              if (personCtrl.text.trim().isEmpty || descCtrl.text.trim().isEmpty) return;
              // Reuse GiftLog entity for social entries with occasion = type
              context.read<AppState>().saveGiftLog(GiftLog(
                id: const Uuid().v4(), personName: personCtrl.text.trim(),
                occasion: type, giftDescription: descCtrl.text.trim(),
                cost: double.tryParse(amtCtrl.text), date: DateTime.now(),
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
      appBar: AppBar(title: Text('Social Ledger', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.income, icon: const Icon(Icons.add), label: const Text('Add Entry'),
        onPressed: () => _showAdd(context)),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        // Social entries are stored as GiftLogs with a recognizable type as occasion
        final entries = state.giftLogs.where((g) => _types.contains(g.occasion)).toList();
        if (entries.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.people_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('No social entries yet', style: TextStyle(color: AnalysisColors.textSecondary)),
          const SizedBox(height: 8), Text('Track favors, loans & social notes', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
        ]));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: entries.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final e = entries[i];
            final isLoan = e.occasion.contains('Loan');
            return GlassCard(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AnalysisColors.income.withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(isLoan ? Icons.currency_rupee_rounded : Icons.people_rounded, color: AnalysisColors.income, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.personName, style: TextTokens.textTheme.titleMedium),
                Text('${e.occasion} • ${e.giftDescription}', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                if (e.cost != null) Text('₹${e.cost!.toStringAsFixed(0)}', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.income)),
              ])),
              IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20), onPressed: () => state.deleteGiftLog(e.id)),
            ]));
          },
        );
      }),
    );
  }
}
