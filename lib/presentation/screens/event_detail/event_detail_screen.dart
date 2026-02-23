import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/enums/app_enums.dart';
import '../../../domain/entities/entities.dart';
import '../../../core/constants/category_constants.dart';

class EventDetailScreen extends StatelessWidget {
  final LifeEvent event;
  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final fd = event.financialDetail;
    final isExpense = fd?.transactionType == TransactionType.debit;
    final catDef = _findCategory(event.category);
    final catColor = catDef?.color ?? AppTheme.accentBlue;
    final catIcon = catDef?.icon ?? Icons.circle;

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppTheme.primaryDark,
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [catColor.withValues(alpha: 0.2), AppTheme.primaryDark],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 50),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(catIcon, size: 32, color: catColor),
                      ),
                      const SizedBox(height: 12),
                      if (fd != null)
                        Text(
                          '${isExpense ? "-" : "+"}${Money.fromRupees(fd.amount).format()}',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: isExpense ? AppTheme.accentRed : AppTheme.accentGreen),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.accentRed),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppTheme.cardDark,
                      title: const Text('Delete Event'),
                      content: const Text('This cannot be undone.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Delete', style: TextStyle(color: AppTheme.accentRed)),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && context.mounted) {
                    final state = Provider.of<AppState>(context, listen: false);
                    await state.deleteEvent(event.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(event.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 4),
                  Text(event.category, style: TextStyle(fontSize: 14, color: catColor, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 16),

                  // Date & Time
                  _detailCard(children: [
                    _detailRow(Icons.calendar_today_rounded, 'Date', DateFormat('EEEE, d MMMM yyyy').format(event.eventDateTime), AppTheme.accentBlue),
                    _detailRow(Icons.access_time_rounded, 'Time', DateFormat('h:mm a').format(event.eventDateTime), AppTheme.accentPurple),
                    _detailRow(Icons.category_rounded, 'Type', event.eventType.label, catColor),
                  ]),
                  const SizedBox(height: 12),

                  // Financial details
                  if (fd != null) ...[
                    _detailCard(children: [
                      _detailRow(Icons.swap_horiz_rounded, 'Transaction', fd.transactionType.label,
                          isExpense ? AppTheme.accentRed : AppTheme.accentGreen),
                      _detailRow(Icons.payments_rounded, 'Amount', Money.fromRupees(fd.amount).format(),
                          isExpense ? AppTheme.accentRed : AppTheme.accentGreen),
                      if (fd.paymentPlatform != null)
                        _detailRow(Icons.payment_rounded, 'Platform', fd.paymentPlatform!, AppTheme.accentBlue),
                      if (fd.isReimbursed) ...[
                        _detailRow(Icons.undo_rounded, 'Reimbursed', Money.fromRupees(fd.reimbursedAmount).format(), AppTheme.accentGreen),
                        _detailRow(Icons.account_balance_wallet_rounded, 'Net Cost', Money.fromRupees(fd.netAmount).format(), AppTheme.accentOrange),
                      ],
                    ]),
                    const SizedBox(height: 12),
                  ],

                  // Notes
                  if (event.notes != null && event.notes!.isNotEmpty) ...[
                    _detailCard(children: [
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Row(children: [
                          Icon(Icons.notes_rounded, size: 18, color: AppTheme.accentPurple),
                          SizedBox(width: 8),
                          Text('Notes', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textMuted)),
                        ]),
                      ),
                      Text(event.notes!, style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary, height: 1.5)),
                    ]),
                    const SizedBox(height: 12),
                  ],

                  // Mood
                  if (event.moodLevel != null)
                    _detailCard(children: [
                      _detailRow(Icons.emoji_emotions_rounded, 'Mood', event.moodLevel!.label, AppTheme.accentPink),
                    ]),

                  // Metadata
                  const SizedBox(height: 16),
                  Text('Created: ${DateFormat('d MMM yyyy, h:mm a').format(event.createdAt)}',
                      style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  if (event.updatedAt != event.createdAt)
                    Text('Updated: ${DateFormat('d MMM yyyy, h:mm a').format(event.updatedAt)}',
                        style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                ],
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
    );
  }

  Widget _detailCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary))),
        ],
      ),
    );
  }

  CategoryDef? _findCategory(String path) {
    for (final cat in CategoryConstants.defaultCategories.reversed) {
      if (path.contains(cat.name)) return cat;
    }
    return null;
  }
}
