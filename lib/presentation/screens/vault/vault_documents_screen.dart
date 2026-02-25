import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class VaultDocumentsScreen extends StatelessWidget {
  const VaultDocumentsScreen({super.key});

  static const _categories = ['Passport', 'Insurance', 'Property', 'Medical', 'Vehicle', 'Finance', 'Education', 'Other'];

  void _showAdd(BuildContext context) {
    final titleCtrl = TextEditingController();
    String category = 'Passport';
    DateTime? expiryDate;
    showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, ss) => AlertDialog(
        backgroundColor: AnalysisColors.layer1,
        title: Text('Add Document', style: TextTokens.textTheme.titleLarge),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titleCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Document Name', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: category, dropdownColor: AnalysisColors.layer2,
            style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: InputDecoration(labelText: 'Category', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary))),
            onChanged: (v) => ss(() => category = v!),
            items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList()),
          ListTile(contentPadding: EdgeInsets.zero,
            title: Text(expiryDate == null ? 'Set Expiry Date (optional)' : 'Expires: ${expiryDate!.day}/${expiryDate!.month}/${expiryDate!.year}',
              style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13)),
            trailing: Icon(Icons.calendar_today_rounded, color: AnalysisColors.accentPrimary, size: 18),
            onTap: () async {
              final d = await showDatePicker(context: ctx, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2050));
              if (d != null) ss(() => expiryDate = d);
            }),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentPrimary),
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              context.read<AppState>().saveVaultDocument(VaultDocument(
                id: const Uuid().v4(), title: titleCtrl.text.trim(), category: category,
                filePath: '', expiryDate: expiryDate, addedAt: DateTime.now(),
              ));
              Navigator.pop(ctx);
            },
            child: const Text('Save')),
        ],
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(title: Text('Document Vault', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.accentPrimary, icon: const Icon(Icons.add), label: const Text('Add Document'),
        onPressed: () => _showAdd(context)),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final docs = state.vaultDocuments;
        if (docs.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.lock_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('No documents stored yet', style: TextStyle(color: AnalysisColors.textSecondary)),
        ]));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: docs.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final d = docs[i];
            final expiring = d.expiryDate != null && d.expiryDate!.difference(DateTime.now()).inDays <= 30;
            return GlassCard(padding: const EdgeInsets.all(16), child: Row(children: [
              Container(padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: (expiring ? AnalysisColors.expense : AnalysisColors.accentPrimary).withOpacity(0.15), shape: BoxShape.circle),
                child: Icon(Icons.description_rounded, color: expiring ? AnalysisColors.expense : AnalysisColors.accentPrimary, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.title, style: TextTokens.textTheme.titleMedium),
                Text(d.category, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                if (d.expiryDate != null) Text(
                  expiring ? '⚠ Expires ${d.expiryDate!.day}/${d.expiryDate!.month}/${d.expiryDate!.year}' : 'Expires ${d.expiryDate!.day}/${d.expiryDate!.month}/${d.expiryDate!.year}',
                  style: TextTokens.textTheme.bodySmall?.copyWith(color: expiring ? AnalysisColors.expense : AnalysisColors.textTertiary)),
              ])),
              IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20), onPressed: () => state.deleteVaultDocument(d.id)),
            ]));
          },
        );
      }),
    );
  }
}
