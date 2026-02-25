import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class GiftLogScreen extends StatelessWidget {
  const GiftLogScreen({super.key});

  void _showAdd(BuildContext context) {
    final personCtrl = TextEditingController();
    final occasionCtrl = TextEditingController();
    final giftCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AnalysisColors.layer1,
      title: Text('Log Gift', style: TextTokens.textTheme.titleLarge),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        _f(personCtrl, 'Person\'s Name'), const SizedBox(height: 10),
        _f(occasionCtrl, 'Occasion (Birthday, Wedding...)'), const SizedBox(height: 10),
        _f(giftCtrl, 'What you gifted'), const SizedBox(height: 10),
        _f(costCtrl, 'Cost (optional)', isNum: true),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.catFood),
          onPressed: () {
            if (personCtrl.text.trim().isEmpty || giftCtrl.text.trim().isEmpty) return;
            context.read<AppState>().saveGiftLog(GiftLog(
              id: const Uuid().v4(), personName: personCtrl.text.trim(),
              occasion: occasionCtrl.text.trim(), giftDescription: giftCtrl.text.trim(),
              cost: double.tryParse(costCtrl.text), date: DateTime.now(),
            ));
            Navigator.pop(ctx);
          },
          child: const Text('Save')),
      ],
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
      appBar: AppBar(title: Text('Gift Log', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.catFood, icon: const Icon(Icons.add), label: const Text('Log Gift'),
        onPressed: () => _showAdd(context)),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final logs = state.giftLogs;
        if (logs.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.card_giftcard_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('No gifts logged yet', style: TextStyle(color: AnalysisColors.textSecondary)),
        ]));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: logs.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final g = logs[i];
            return GlassCard(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AnalysisColors.catFood.withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(Icons.card_giftcard_rounded, color: AnalysisColors.catFood, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(g.personName, style: TextTokens.textTheme.titleMedium),
                Text('${g.occasion} • ${g.giftDescription}', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                if (g.cost != null) Text('₹${g.cost!.toStringAsFixed(0)}', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.income)),
              ])),
              IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20), onPressed: () => state.deleteGiftLog(g.id)),
            ]));
          },
        );
      }),
    );
  }
}
