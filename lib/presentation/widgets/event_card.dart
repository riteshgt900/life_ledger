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
    final catColor = catDef?.color ?? AppTheme.accentBlue;
    final catIcon = catDef?.icon ?? Icons.circle;

    return Dismissible(
      key: Key(event.id),
      direction: onDismissed != null ? DismissDirection.endToStart : DismissDirection.none,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.accentRed.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: AppTheme.accentRed),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppTheme.cardDark,
            title: const Text('Delete Event'),
            content: const Text('Are you sure you want to delete this event?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Delete', style: TextStyle(color: AppTheme.accentRed)),
              ),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) => onDismissed?.call(),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.dividerColor.withValues(alpha: 0.5)),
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
              const SizedBox(width: 12),

              // Title & category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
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
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.accentGreen.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'REIMBURSED',
                              style: TextStyle(fontSize: 8, color: AppTheme.accentGreen, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                        if (fd?.paymentPlatform != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            fd!.paymentPlatform!,
                            style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
                          ),
                        ],
                      ],
                    ),
                    if (event.notes != null && event.notes!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          event.notes!,
                          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),

              // Amount
              if (fd != null) ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isExpense ? "-" : "+"}${Money.fromRupees(fd.amount).format()}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isExpense ? AppTheme.accentRed : AppTheme.accentGreen,
                      ),
                    ),
                    if (fd.isReimbursed && fd.reimbursedAmount > 0)
                      Text(
                        'Net: ${Money.fromRupees(fd.netAmount).format()}',
                        style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
                      ),
                    Text(
                      DateFormat('h:mm a').format(event.eventDateTime),
                      style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ] else ...[
                // Non-financial event time
                Text(
                  DateFormat('h:mm a').format(event.eventDateTime),
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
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
