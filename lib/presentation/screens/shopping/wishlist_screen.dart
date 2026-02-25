import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  void _showAdd(BuildContext context) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AnalysisColors.layer1,
      title: Text('Add to Wishlist', style: TextTokens.textTheme.titleLarge),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        _f(nameCtrl, 'Item Name'),
        const SizedBox(height: 10),
        _f(priceCtrl, 'Target Price (optional)', isNum: true),
        const SizedBox(height: 10),
        _f(urlCtrl, 'URL (optional)'),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AnalysisColors.textSecondary))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.expense),
          onPressed: () {
            if (nameCtrl.text.trim().isEmpty) return;
            context.read<AppState>().saveWishlistItem(WishlistItem(
              id: const Uuid().v4(), name: nameCtrl.text.trim(),
              targetPrice: double.tryParse(priceCtrl.text),
              url: urlCtrl.text.trim().isEmpty ? null : urlCtrl.text.trim(),
            ));
            Navigator.pop(ctx);
          },
          child: const Text('Add')),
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
      appBar: AppBar(title: Text('Wishlist', style: TextTokens.textTheme.headlineSmall), backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AnalysisColors.expense, icon: const Icon(Icons.add), label: const Text('Add Item'),
        onPressed: () => _showAdd(context)),
      body: Consumer<AppState>(builder: (ctx, state, _) {
        final items = state.wishlistItems;
        if (items.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.favorite_rounded, size: 64, color: AnalysisColors.textTertiary),
          const SizedBox(height: 16), Text('Your wishlist is empty', style: TextStyle(color: AnalysisColors.textSecondary)),
        ]));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          itemCount: items.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final item = items[i];
            return GlassCard(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: Row(children: [
              GestureDetector(
                onTap: () => state.toggleWishlistPurchased(item),
                child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: item.isPurchased ? AnalysisColors.income : Colors.transparent,
                    border: Border.all(color: item.isPurchased ? AnalysisColors.income : AnalysisColors.textTertiary, width: 2),
                    shape: BoxShape.circle),
                  child: item.isPurchased ? const Icon(Icons.check, color: Colors.white, size: 16) : null)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.name, style: TextTokens.textTheme.titleMedium?.copyWith(
                  decoration: item.isPurchased ? TextDecoration.lineThrough : null,
                  color: item.isPurchased ? AnalysisColors.textTertiary : AnalysisColors.textPrimary)),
                if (item.targetPrice != null)
                  Text('Target: ₹${item.targetPrice!.toStringAsFixed(2)}', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.income)),
              ])),
              IconButton(icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim, size: 20), onPressed: () => state.deleteWishlistItem(item.id)),
            ]));
          },
        );
      }),
    );
  }
}
