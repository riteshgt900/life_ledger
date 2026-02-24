import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/enums/app_enums.dart';
import '../../../domain/entities/entities.dart';
import '../../../core/constants/category_constants.dart';

class EventCard extends StatelessWidget {
  final LifeEvent event;
  final VoidCallback? onDismissed;
  final VoidCallback? onTap;

  const EventCard({
    super.key,
    required this.event,
    this.onDismissed,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fd = event.financialDetail;
    final isExpense = fd?.transactionType == TransactionType.debit;



    final catDef = _findCategory(event.category);
    final catColor = catDef?.color ?? AnalysisColors.accentPrimary;
    final catIcon = catDef?.icon ?? Icons.circle;

    return Dismissible(
      key: Key(event.id),
      direction: onDismissed != null ? DismissDirection.endToStart : DismissDirection.none,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20),
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: AnalysisColors.expense.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_rounded, color: AnalysisColors.expense),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            alignment: Alignment.topCenter,
            backgroundColor: AnalysisColors.layer2,
            title: Text('Delete Event'),
            content: Text('Are you sure you want to delete this event?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text('Delete', style: TextStyle(color: AnalysisColors.expense)),
              ),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) => onDismissed?.call(),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AnalysisColors.layer2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AnalysisColors.divider.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              // Category icon
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: catColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(catIcon, size: 20, color: catColor),
              ),
              SizedBox(width: 12),

              // Title & category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AnalysisColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            event.category,
                            style: TextStyle(fontSize: 11, color: catColor, fontWeight: FontWeight.w500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (fd?.isReimbursed == true) ...[
                          SizedBox(width: 6),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AnalysisColors.income.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'REIMBURSED',
                              style: TextStyle(fontSize: 8, color: AnalysisColors.income, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                        if (fd?.paymentPlatform != null) ...[
                          SizedBox(width: 6),
                          Text(
                            fd!.paymentPlatform!,
                            style: TextStyle(fontSize: 10, color: AnalysisColors.textTertiary),
                          ),
                        ],
                      ],
                    ),
                    if (event.notes != null && event.notes!.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 3),
                        child: Text(
                          event.notes!,
                          style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),

              // Amount
              if (fd != null) ...[
                SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isExpense ? "-" : "+"}${Money.fromRupees(fd.amount).format()}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isExpense ? AnalysisColors.expense : AnalysisColors.income,
                      ),
                    ),
                    if (fd.isReimbursed && fd.reimbursedAmount > 0)
                      Text(
                        'Net: ${Money.fromRupees(fd.netAmount).format()}',
                        style: TextStyle(fontSize: 10, color: AnalysisColors.textTertiary),
                      ),
                    Text(
                      DateFormat('h:mm a').format(event.eventDateTime),
                      style: TextStyle(fontSize: 10, color: AnalysisColors.textTertiary),
                    ),
                  ],
                ),
              ] else ...[
                // Non-financial event time
                Text(
                  DateFormat('h:mm a').format(event.eventDateTime),
                  style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  CategoryDef? _findCategory(String path) {
    // Find the deepest matching category
    for (final cat in CategoryConstants.defaultCategories.reversed) {
      if (path.contains(cat.name)) return cat;
    }
    return null;
  }
}
