import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class VehicleLogsScreen extends StatelessWidget {
  const VehicleLogsScreen({super.key});

  static const _logTypes = ['Service', 'Fuel', 'Insurance', 'Registration', 'Repair', 'Tyres', 'Other'];

  void _showAdd(BuildContext context) {
    final vehicleCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String logType = 'Service';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Log Vehicle Entry', style: TextTokens.textTheme.titleLarge),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: vehicleCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Vehicle Name (e.g. Car, Bike)', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(value: logType, dropdownColor: AnalysisColors.layer2,
            style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Log Type', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary))),
            onChanged: (v) => ss(() => logType = v!),
            items: _logTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList()),
          const SizedBox(height: 10),
          TextField(controller: costCtrl, keyboardType: TextInputType.number, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Cost (optional)', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
          const SizedBox(height: 10),
          TextField(controller: notesCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Notes (optional)', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.expenseDim),
            onPressed: () {
              if (vehicleCtrl.text.trim().isEmpty) return;
              context.read<AppState>().saveVehicleLog(VehicleLog(
                id: const Uuid().v4(), date: DateTime.now(),
                vehicleName: vehicleCtrl.text.trim(), logType: logType,
                cost: double.tryParse(costCtrl.text),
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
      appBar: AppBar(title: Text('Vehicle Logs', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.expenseDim, icon: const Icon(Icons.add), label: const Text('Add Log'),
        onPressed: () => _showAdd(context)),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final logs = state.vehicleLogs;
        if (logs.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.directions_car_filled_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('No vehicle logs yet', style: TextStyle(color: AnalysisColors.textSecondary)),
        ]));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: logs.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final l = logs[i];
            return GlassCard(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AnalysisColors.expenseDim.withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(Icons.directions_car_filled_rounded, color: AnalysisColors.expenseDim, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${l.vehicleName} — ${l.logType}', style: TextTokens.textTheme.titleMedium),
                Text('${l.date.day}/${l.date.month}/${l.date.year}${l.cost != null ? ' • ₹${l.cost!.toStringAsFixed(0)}' : ''}',
                  style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                if (l.notes != null) Text(l.notes!, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textTertiary)),
              ])),
              IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20), onPressed: () => state.deleteVehicleLog(l.id)),
            ]));
          },
        );
      }),
    );
  }
}
