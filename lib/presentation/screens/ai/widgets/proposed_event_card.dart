import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:life_ledger/core/theme/text_tokens.dart';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:life_ledger/core/theme/spacing.dart';
import 'package:life_ledger/core/components/glass_card.dart';
import 'package:life_ledger/domain/models/ai_parsed_response.dart';
import 'package:life_ledger/core/utils/app_state.dart';

class ProposedEventCard extends StatefulWidget {
  final AIParsedEvent event;
  final VoidCallback onSaved;
  final VoidCallback onDiscard;

  const ProposedEventCard({
    super.key,
    required this.event,
    required this.onSaved,
    required this.onDiscard,
  });

  @override
  State<ProposedEventCard> createState() => _ProposedEventCardState();
}

class _ProposedEventCardState extends State<ProposedEventCard> {
  bool _isSaving = false;
  bool _isSaved = false;

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);

    try {
      final state = Provider.of<AppState>(context, listen: false);
      
      final isExpense = widget.event.type == 'expense';
      final categoryPath = widget.event.subcategory != null 
          ? '${widget.event.category} > ${widget.event.subcategory}' 
          : widget.event.category;

      final date = widget.event.date ?? DateTime.now();

      if (isExpense) {
        await state.addExpense(
          title: widget.event.title,
          amount: widget.event.amount,
          category: categoryPath,
          date: date,
          notes: widget.event.description,
        );
      } else {
        await state.addIncome(
          title: widget.event.title,
          amount: widget.event.amount,
          category: categoryPath,
          date: date,
          notes: widget.event.description,
        );
      }

      if (mounted) {
        setState(() {
          _isSaving = false;
          _isSaved = true;
        });
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving: $e"), backgroundColor: AnalysisColors.expense),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isSaved) {
      return GlassCard(
        backgroundColor: AnalysisColors.income.withOpacity(0.1),
        border: Border.all(color: AnalysisColors.income.withOpacity(0.3)),
        child: Padding(
          padding: const EdgeInsets.all(SpacingTokens.p3),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: AnalysisColors.income, size: 20),
              const SizedBox(width: SpacingTokens.p2),
              Text("Saved: ${widget.event.title}", style: TextTokens.textTheme.bodyMedium),
            ],
          ),
        ),
      );
    }

    final isExpense = widget.event.type == 'expense';
    final color = isExpense ? AnalysisColors.expense : AnalysisColors.income;

    return GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                  color: color,
                  size: 16,
                ),
                const SizedBox(width: SpacingTokens.p2),
                Text(
                  isExpense ? "EXPENSE" : "INCOME",
                  style: TextTokens.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  "${(widget.event.confidence * 100).toInt()}% match",
                  style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary),
                ),
              ],
            ),
            const SizedBox(height: SpacingTokens.p2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.event.title,
                    style: TextTokens.textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(widget.event.amount),
                  style: TextTokens.amountM.copyWith(color: AnalysisColors.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: SpacingTokens.p2),
             Row(
              children: [
                Icon(Icons.category_outlined, size: 14, color: AnalysisColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  widget.event.category + (widget.event.subcategory != null ? " > ${widget.event.subcategory}" : ""),
                  style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: SpacingTokens.p4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onDiscard,
                     style: OutlinedButton.styleFrom(
                      foregroundColor: AnalysisColors.textSecondary,
                      side: const BorderSide(color: AnalysisColors.borderDefault),
                    ),
                    child: const Text('Discard'),
                  ),
                ),
                const SizedBox(width: SpacingTokens.p3),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AnalysisColors.accentPrimary,
                      foregroundColor: AnalysisColors.textInverse,
                    ),
                    child: _isSaving 
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Confirm'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
