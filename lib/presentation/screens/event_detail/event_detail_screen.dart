import 'dart:io';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:life_ledger/core/utils/app_toast.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/enums/app_enums.dart';
import '../../../domain/entities/entities.dart';
import '../../../core/constants/category_constants.dart';
import '../debt/split_expense_sheet.dart';

class EventDetailScreen extends StatelessWidget {
  final LifeEvent event;
  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final fd = event.financialDetail;
    final isExpense = fd?.transactionType == TransactionType.debit;
    final catDef = _findCategory(event.category);
    final catColor = catDef?.color ?? AnalysisColors.accentPrimary;
    final catIcon = catDef?.icon ?? Icons.circle;

    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AnalysisColors.layer0,
            expandedHeight: 180,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [catColor.withValues(alpha: 0.2), AnalysisColors.layer0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(height: 50),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(catIcon, size: 32, color: catColor),
                      ),
                      SizedBox(height: 12),
                      if (fd != null)
                        Text(
                          '${isExpense ? "-" : "+"}${Money.fromRupees(fd.amount).format()}',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: isExpense ? AnalysisColors.expense : AnalysisColors.income),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              if (fd != null && fd.transactionType == TransactionType.debit)
                IconButton(
                  icon: Icon(Icons.call_split_rounded, color: AnalysisColors.textPrimary),
                  onPressed: () async {
                    final result = await showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (ctx) => SplitExpenseSheet(originalEvent: event),
                    );
                    if (result == true && context.mounted) {
                      AppToast.show(context, 'Expense splitted! Details added to Debt manager.');
                    }
                  },
                ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expense),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      alignment: Alignment.topCenter,
                      backgroundColor: AnalysisColors.layer2,
                      title: Text('Delete Event'),
                      content: Text('This cannot be undone.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel')),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text('Delete', style: TextStyle(color: AnalysisColors.expense)),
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
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(event.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                  SizedBox(height: 4),
                  Text(event.category, style: TextStyle(fontSize: 14, color: catColor, fontWeight: FontWeight.w500)),
                  SizedBox(height: 16),

                  // Date & Time
                  _detailCard(children: [
                    _detailRow(Icons.calendar_today_rounded, 'Date', DateFormat('EEEE, d MMMM yyyy').format(event.eventDateTime), AnalysisColors.accentPrimary),
                    _detailRow(Icons.access_time_rounded, 'Time', DateFormat('h:mm a').format(event.eventDateTime), AnalysisColors.accentPurple),
                    _detailRow(Icons.category_rounded, 'Type', event.eventType.label, catColor),
                  ]),
                  SizedBox(height: 12),

                  // Financial details
                  if (fd != null) ...[
                    _detailCard(children: [
                      _detailRow(Icons.swap_horiz_rounded, 'Transaction', fd.transactionType.label,
                          isExpense ? AnalysisColors.expense : AnalysisColors.income),
                      _detailRow(Icons.payments_rounded, 'Amount', Money.fromRupees(fd.amount).format(),
                          isExpense ? AnalysisColors.expense : AnalysisColors.income),
                      if (fd.paymentPlatform != null)
                        _detailRow(Icons.payment_rounded, 'Platform', fd.paymentPlatform!, AnalysisColors.accentPrimary),
                      if (fd.isReimbursed) ...[
                        _detailRow(Icons.undo_rounded, 'Reimbursed', Money.fromRupees(fd.reimbursedAmount).format(), AnalysisColors.income),
                        _detailRow(Icons.account_balance_wallet_rounded, 'Net Cost', Money.fromRupees(fd.netAmount).format(), AnalysisColors.accentTertiary),
                      ],
                    ]),
                    SizedBox(height: 12),
                  ],

                  // Debt Settlement Button
                  if (fd != null && fd.isReimbursable && !fd.isReimbursed && fd.forPersonId != null) ...[
                     FutureBuilder<List<Person>>(
                       future: Provider.of<AppState>(context, listen: false).getPersons(),
                       builder: (context, snapshot) {
                         final person = snapshot.data?.where((p) => p.id == fd.forPersonId).firstOrNull;
                         if (person == null) return const SizedBox.shrink();
                         return Container(
                           width: double.infinity,
                           margin: const EdgeInsets.only(bottom: 12),
                           padding: const EdgeInsets.all(16),
                           decoration: BoxDecoration(
                             color: AnalysisColors.income.withValues(alpha: 0.1),
                             borderRadius: BorderRadius.circular(16),
                             border: Border.all(color: AnalysisColors.income.withValues(alpha: 0.3)),
                           ),
                           child: Column(
                             children: [
                               Row(
                                 children: [
                                   Icon(Icons.person_outline_rounded, size: 20, color: AnalysisColors.income),
                                   const SizedBox(width: 8),
                                   Text(
                                     'Owed by ${person.name}',
                                     style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AnalysisColors.income),
                                   ),
                                 ],
                               ),
                               const SizedBox(height: 16),
                               ElevatedButton.icon(
                                 onPressed: () async {
                                   final confirmed = await showDialog<bool>(
                                     context: context,
                                     builder: (ctx) => AlertDialog(
                                       backgroundColor: AnalysisColors.layer2,
                                       title: const Text('Settle Debt'),
                                       content: Text('Mark this expense as paid by ${person.name}?'),
                                       actions: [
                                         TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                         TextButton(
                                           onPressed: () => Navigator.pop(ctx, true),
                                           child: Text('Settle', style: TextStyle(color: AnalysisColors.income, fontWeight: FontWeight.bold)),
                                         ),
                                       ],
                                     ),
                                   );
                                   if (confirmed == true && context.mounted) {
                                     await Provider.of<AppState>(context, listen: false).settleEventDebt(event.id);
                                     AppToast.show(context, 'Settled with ${person.name}', type: 'success');
                                   }
                                 },
                                 icon: const Icon(Icons.check_circle_outline_rounded),
                                 label: const Text('Settle this Debt', style: TextStyle(fontWeight: FontWeight.bold)),
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: AnalysisColors.income,
                                   foregroundColor: Colors.white,
                                   minimumSize: const Size(double.infinity, 48),
                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                   elevation: 0,
                                 ),
                               ),
                             ],
                           ),
                         );
                       }
                     ),
                  ],

                  // Notes
                  if (event.notes != null && event.notes!.isNotEmpty) ...[
                    _detailCard(children: [
                      Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Row(children: [
                          Icon(Icons.notes_rounded, size: 18, color: AnalysisColors.accentPurple),
                          SizedBox(width: 8),
                          Text('Notes', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AnalysisColors.textTertiary)),
                        ]),
                      ),
                      Text(event.notes!, style: TextStyle(fontSize: 14, color: AnalysisColors.textPrimary, height: 1.5)),
                    ]),
                    SizedBox(height: 12),
                  ],

                  // Mood
                  if (event.moodLevel != null)
                    _detailCard(children: [
                      _detailRow(Icons.emoji_emotions_rounded, 'Mood', event.moodLevel!.label, AnalysisColors.catEntertainment),
                    ]),

                  // Metadata
                  SizedBox(height: 16),
                  Text('Created: ${DateFormat('d MMM yyyy, h:mm a').format(event.createdAt)}',
                      style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
                  if (event.updatedAt != event.createdAt)
                    Text('Updated: ${DateFormat('d MMM yyyy, h:mm a').format(event.updatedAt)}',
                        style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
                        
                  // Receipt Image
                  if (event.receiptImagePath != null) ...[
                    SizedBox(height: 24),
                    Text('Attached Receipt', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
                    SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(
                        File(event.receiptImagePath!),
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AnalysisColors.layer2,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AnalysisColors.divider),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.image_not_supported_rounded, color: AnalysisColors.textTertiary, size: 40),
                                SizedBox(height: 8),
                                Text('Image file missing or deleted', style: TextStyle(color: AnalysisColors.textSecondary)),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
    );
  }

  Widget _detailCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AnalysisColors.divider),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          SizedBox(width: 10),
          Text('$label: ', style: TextStyle(fontSize: 13, color: AnalysisColors.textTertiary)),
          Expanded(child: Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary))),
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
