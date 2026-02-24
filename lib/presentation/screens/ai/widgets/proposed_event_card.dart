import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:life_ledger/core/theme/text_tokens.dart';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:life_ledger/core/theme/app_theme.dart';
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

      if (widget.event.type == 'budget') {
        await state.saveBudget(
          category: categoryPath,
          amount: widget.event.amount,
        );
      } else if (widget.event.type == 'savings_goal') {
        await state.saveSavingsGoal(
          name: widget.event.title,
          targetAmount: widget.event.amount,
          currentAmount: 0,
          targetDate: date,
        );
      } else if (widget.event.type == 'debt') {
        // First add the person if they don't exist, though we just add a new person for simplicity here.
        // It's a bit complex, but we'll add the person then wait? Actually just adding the person shows them on Debt screen.
        await state.addPerson(widget.event.title, notes: widget.event.description);
      } else if (widget.event.type == 'trip') {
        final id = DateTime.now().millisecondsSinceEpoch.toString();
        await state.saveTrip(
          id: id,
          name: widget.event.title,
          destination: widget.event.category,
        );
      } else if (widget.event.type == 'subscription') {
        await state.saveBillReminder(
          title: widget.event.title,
          amount: widget.event.amount,
          category: categoryPath ?? 'Subscriptions',
          dueDay: date.day,
          notes: widget.event.description ?? 'AI detected subscription',
        );
      } else if (isExpense) {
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
          padding: EdgeInsets.all(SpacingTokens.p3),
          child: Row(
            children: [
              Icon(Icons.check_circle, color: AnalysisColors.income, size: 20),
              SizedBox(width: SpacingTokens.p2),
              Text("Saved: ${widget.event.title}", style: TextTokens.textTheme.bodyMedium),
            ],
          ),
        ),
      );
    }

    final isExpense = widget.event.type == 'expense';
    final isIncome = widget.event.type == 'income';
    
    Color color = AnalysisColors.textPrimary;
    IconData icon = Icons.auto_awesome;
    String label = widget.event.type.toUpperCase();

    if (isExpense) { color = AnalysisColors.expense; icon = Icons.arrow_downward; }
    else if (isIncome) { color = AnalysisColors.income; icon = Icons.arrow_upward; }
    else if (widget.event.type == 'budget') { color = AnalysisColors.accentPurple; icon = Icons.pie_chart_rounded; }
    else if (widget.event.type == 'savings_goal') { color = AnalysisColors.accentPrimary; icon = Icons.savings_rounded; label = 'SAVINGS GOAL'; }
    else if (widget.event.type == 'debt') { color = AnalysisColors.accentTertiary; icon = Icons.handshake_rounded; }
    else if (widget.event.type == 'trip') { color = AnalysisColors.income; icon = Icons.flight_takeoff_rounded; }
    else if (widget.event.type == 'subscription') { color = AnalysisColors.accentPurple; icon = Icons.event_repeat_rounded; }

    return GlassCard(
      child: Padding(
        padding: EdgeInsets.all(SpacingTokens.p4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 16),
                SizedBox(width: SpacingTokens.p2),
                Text(
                  label,
                  style: TextTokens.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.bold),
                ),
                Spacer(),
                Text(
                  "${(widget.event.confidence * 100).toInt()}% match",
                  style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary),
                ),
              ],
            ),
            SizedBox(height: SpacingTokens.p2),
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
                  NumberFormat.currency(symbol: 'â‚¹', decimalDigits: 0).format(widget.event.amount),
                  style: TextTokens.amountM.copyWith(color: AnalysisColors.textPrimary),
                ),
              ],
            ),
            SizedBox(height: SpacingTokens.p2),
             Row(
              children: [
                Icon(Icons.category_outlined, size: 14, color: AnalysisColors.textSecondary),
                SizedBox(width: 4),
                Text(
                  widget.event.category + (widget.event.subcategory != null ? " > ${widget.event.subcategory}" : ""),
                  style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary),
                ),
              ],
            ),
            SizedBox(height: SpacingTokens.p4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onDiscard,
                     style: OutlinedButton.styleFrom(
                      foregroundColor: AnalysisColors.textSecondary,
                      side: BorderSide(color: AnalysisColors.borderDefault),
                    ),
                    child: Text('Discard'),
                  ),
                ),
                SizedBox(width: SpacingTokens.p3),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AnalysisColors.accentPrimary,
                      foregroundColor: AnalysisColors.textInverse,
                    ),
                    child: _isSaving 
                        ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AnalysisColors.textPrimary))
                        : Text('Confirm'),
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
