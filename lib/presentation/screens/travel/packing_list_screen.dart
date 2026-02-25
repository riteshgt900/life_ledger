import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

/// Shows packing checklist for a specific trip
class PackingListScreen extends StatefulWidget {
  final Trip trip;
  const PackingListScreen({super.key, required this.trip});

  @override
  State<PackingListScreen> createState() => _PackingListScreenState();
}

class _PackingListScreenState extends State<PackingListScreen> {
  List<PackingItem> _items = [];
  bool _loading = true;

  static const _cats = ['Clothing', 'Electronics', 'Toiletries', 'Documents', 'Medicines', 'Food', 'Other'];

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await context.read<AppState>().getPackingItemsForTrip(widget.trip.id);
    if (mounted) setState(() { _items = items; _loading = false; });
  }

  Future<void> _toggle(PackingItem item) async {
    await context.read<AppState>().togglePackingItem(item);
    await _loadItems();
  }

  Future<void> _delete(String id) async {
    await context.read<AppState>().deletePackingItem(id);
    await _loadItems();
  }

  void _showAdd() {
    final nameCtrl = TextEditingController();
    String category = 'Clothing';
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, ss) => AlertDialog(
      backgroundColor: AnalysisColors.layer1,
      title: Text('Add Item', style: TextTokens.textTheme.titleLarge),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameCtrl, style: TextStyle(color: AnalysisColors.textPrimary),
          decoration: InputDecoration(labelText: 'Item Name', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary)))),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: category, dropdownColor: AnalysisColors.layer2,
          style: TextStyle(color: AnalysisColors.textPrimary),
          decoration: InputDecoration(labelText: 'Category', labelStyle: TextStyle(color: AnalysisColors.textSecondary),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.textTertiary))),
          onChanged: (v) => ss(() => category = v!),
          items: _cats.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList()),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.accentPrimary),
          onPressed: () async {
            if (nameCtrl.text.trim().isEmpty) return;
            await context.read<AppState>().savePackingItem(PackingItem(
              id: const Uuid().v4(), tripId: widget.trip.id,
              name: nameCtrl.text.trim(), category: category,
            ));
            Navigator.pop(ctx);
            await _loadItems();
          },
          child: const Text('Add')),
      ],
    )));
  }

  @override
  Widget build(BuildContext context) {
    final packed = _items.where((i) => i.isPacked).length;
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.trip.name, style: TextTokens.textTheme.headlineSmall),
          Text('$packed / ${_items.length} packed', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
        ]),
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.accentPrimary, icon: const Icon(Icons.add), label: const Text('Add Item'),
        onPressed: _showAdd),
      body: _loading ? const Center(child: CircularProgressIndicator()) :
        _items.isEmpty ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.checklist_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('Packing list is empty', style: TextStyle(color: AnalysisColors.textSecondary)),
        ])) :
        ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: _items.length, separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final item = _items[i];
            return GlassCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), child: Row(children: [
              GestureDetector(
                onTap: () => _toggle(item),
                child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                  width: 26, height: 26,
                  decoration: BoxDecoration(
                    color: item.isPacked ? AnalysisColors.income : Colors.transparent,
                    border: Border.all(color: item.isPacked ? AnalysisColors.income : AnalysisColors.textTertiary, width: 2),
                    shape: BoxShape.circle),
                  child: item.isPacked ? const Icon(Icons.check, color: Colors.white, size: 14) : null)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.name, style: TextTokens.textTheme.titleMedium?.copyWith(
                  decoration: item.isPacked ? TextDecoration.lineThrough : null,
                  color: item.isPacked ? AnalysisColors.textTertiary : AnalysisColors.textPrimary)),
                Text(item.category, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
              ])),
              IconButton(icon: Icon(Icons.close_rounded, color: AnalysisColors.expenseDim, size: 18), onPressed: () => _delete(item.id)),
            ]));
          },
        ),
    );
  }
}
