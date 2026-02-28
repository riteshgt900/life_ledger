import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/color_tokens.dart';
import '../theme/text_tokens.dart';
import '../theme/spacing.dart';
import '../../domain/entities/entities.dart';
import '../../core/enums/app_enums.dart';
import '../constants/category_constants.dart';

class TimelineEventCard extends StatelessWidget {
  final LifeEvent event;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TimelineEventCard({
    super.key,
    required this.event,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final fd = event.financialDetail;
    final isExpense = fd?.transactionType == TransactionType.debit;
    final amountColor = isExpense ? AnalysisColors.expense : AnalysisColors.income;
    final prefix = isExpense ? '-' : '+';

    final catDef = _findCategory(event.category);
    final catColor = catDef?.color ?? AnalysisColors.accentPrimary;
    final catIcon = catDef?.icon ?? Icons.circle;

    return Dismissible(
      key: Key(event.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AnalysisColors.expense.withOpacity(0.2),
          borderRadius: BorderRadius.circular(SpacingTokens.r4),
        ),
        child: Icon(Icons.delete_outline, color: AnalysisColors.expense),
      ),
      confirmDismiss: (direction) async {
        await Haptics.vibrate(HapticsType.medium);
        return true;
      },
      onDismissed: (direction) {
        if (onDelete != null) onDelete!();
      },
      child: GestureDetector(
        onTap: () async {
          if (onTap != null) {
            await Haptics.vibrate(HapticsType.light);
            onTap!();
          }
        },
        child: Container(
          margin: EdgeInsets.symmetric(vertical: SpacingTokens.p2, horizontal: SpacingTokens.p4),
          padding: EdgeInsets.all(SpacingTokens.p3),
          decoration: BoxDecoration(
            color: AnalysisColors.layer2,
            borderRadius: BorderRadius.circular(SpacingTokens.r4),
            border: Border.all(color: AnalysisColors.borderDefault, width: 0.5),
          ),
          child: Row(
            children: [
              // Icon Background
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: catColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(SpacingTokens.r3),
                ),
                child: Icon(catIcon, size: 20, color: catColor),
              ),
              SizedBox(width: SpacingTokens.p3),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: TextTokens.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      event.category.split('>').last.trim(),
                      style: TextTokens.textTheme.labelSmall?.copyWith(
                        color: AnalysisColors.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
  
              // Use Column for alignment
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (fd != null)
                    Text(
                      '$prefix${NumberFormat.currency(symbol: '₹', decimalDigits: 0).format(fd.amount)}',
                      style: TextTokens.amountS.copyWith(
                        color: amountColor,
                      ),
                    )
                  else
                    Text(
                       'Journal',
                       style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textSecondary),
                    ),
                  
                  SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (event.receiptImagePath != null) ...[
                        Icon(Icons.receipt_long_rounded, size: 12, color: AnalysisColors.textTertiary),
                        SizedBox(width: 4),
                      ],
                      Text(
                        DateFormat('h:mm a').format(event.eventDateTime),
                        style: TextTokens.textTheme.labelSmall?.copyWith(
                          color: AnalysisColors.textTertiary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper from original code, adapted
  CategoryDef? _findCategory(String path) {
    for (final cat in CategoryConstants.defaultCategories.reversed) {
      if (path.contains(cat.name)) return cat;
    }
    return null;
  }
}
