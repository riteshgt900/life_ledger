import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class ForexTrackerScreen extends StatelessWidget {
  const ForexTrackerScreen({super.key});

  void _showAdd(BuildContext context) {
    final fromCtrl = TextEditingController(text: 'INR');
    final toCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Log Exchange Rate', style: TextTokens.textTheme.titleLarge),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: TextField(controller: fromCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(labelText: 'From Currency', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary))))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: toCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(labelText: 'To Currency', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary))))),
          ]),
          const SizedBox(height: 12),
          TextField(controller: rateCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Exchange Rate (1 From = ? To)', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
          const SizedBox(height: 12),
          TextField(controller: amtCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Amount Exchanged (optional)', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.income),
            onPressed: () {
              if (fromCtrl.text.trim().isEmpty || toCtrl.text.trim().isEmpty || rateCtrl.text.isEmpty) return;
              context.read<AppState>().saveForexRate(ForexRate(
                id: const Uuid().v4(),
                fromCurrency: fromCtrl.text.trim().toUpperCase(),
                toCurrency: toCtrl.text.trim().toUpperCase(),
                rate: double.tryParse(rateCtrl.text) ?? 0.0,
                recordedAt: DateTime.now(),
              ));
              Navigator.pop(ctx);
            },
            child: const Text('Save')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(title: Text('Forex Tracker', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.income, icon: const Icon(Icons.add), label: const Text('Log Rate'),
        onPressed: () => _showAdd(context)),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final rates = state.forexRates;
        if (rates.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.currency_exchange_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('No exchange rates logged yet', style: TextStyle(color: AnalysisColors.textSecondary)),
          const SizedBox(height: 8), Text('Log rates you got on your trips', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
        ]));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: rates.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final r = rates[i];
            return GlassCard(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AnalysisColors.income.withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(Icons.currency_exchange_rounded, color: AnalysisColors.income, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('1 ${r.fromCurrency} = ${r.rate} ${r.toCurrency}', style: TextTokens.textTheme.titleMedium),
                Text('${r.recordedAt.day}/${r.recordedAt.month}/${r.recordedAt.year}',
                  style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
              ])),
            ]));
          },
        );
      }),
    );
  }
}
