import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class VisionBoardScreen extends StatelessWidget {
  const VisionBoardScreen({super.key});

  void _showAddDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime? targetDate;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AnalysisColors.layer1,
          title: Text('Add Vision', style: TextTokens.textTheme.titleLarge),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: titleCtrl,
              style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Title (e.g. Buy a House)',
                labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              maxLines: 3,
              style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'Why it matters',
                labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                targetDate == null ? 'Set Target Date (optional)' : 'Target: ${targetDate!.day}/${targetDate!.month}/${targetDate!.year}',
                style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 14),
              ),
              trailing: Icon(Icons.calendar_today_rounded, color: AnalysisColors.accentPrimary, size: 20),
              onTap: () async {
                final d = await showDatePicker(context: ctx, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2050));
                if (d != null) setState(() => targetDate = d);
              },
            ),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.catFood),
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                context.read<AppState>().saveVisionBoardItem(VisionBoardItem(
                  id: const Uuid().v4(),
                  title: titleCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  targetDate: targetDate,
                ));
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Vision Board', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.catFood,
        icon: const Icon(Icons.add),
        label: const Text('Add Vision'),
        onPressed: () => _showAddDialog(context),
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final items = state.visionBoardItems;
          if (items.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.visibility_rounded, size: 64, color: AnalysisColors.textTertiary),
              const SizedBox(height: 16),
              Text('Your Vision Board is empty', style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.textSecondary)),
              const SizedBox(height: 8),
              Text('Add goals, dreams, and ambitions', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textTertiary)),
            ]));
          }
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p4, SpacingTokens.p4, 120),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.85),
            itemCount: items.length,
            itemBuilder: (ctx, i) {
              final item = items[i];
              return GlassCard(
                padding: const EdgeInsets.all(SpacingTokens.p3),
                child: Stack(children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: double.infinity, height: 80,
                      decoration: BoxDecoration(
                        color: AnalysisColors.catFood.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.star_rounded, color: AnalysisColors.catFood, size: 40),
                    ),
                    const SizedBox(height: 8),
                    Text(item.title, style: TextTokens.textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(item.description, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (item.targetDate != null) ...[
                      const SizedBox(height: 6),
                      Row(children: [
                        Icon(Icons.flag_rounded, size: 12, color: AnalysisColors.income),
                        const SizedBox(width: 4),
                        Text('${item.targetDate!.day}/${item.targetDate!.month}/${item.targetDate!.year}',
                          style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.income)),
                      ]),
                    ],
                  ]),
                  Positioned(
                    top: 0, right: 0,
                    child: GestureDetector(
                      onTap: () => state.deleteVisionBoardItem(item.id),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: AnalysisColors.expenseDim.withOpacity(0.2), shape: BoxShape.circle),
                        child: Icon(Icons.close_rounded, size: 14, color: AnalysisColors.expenseDim),
                      ),
                    ),
                  ),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
