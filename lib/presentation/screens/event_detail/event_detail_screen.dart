import 'dart:io';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:life_ledger/core/utils/app_toast.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/enums/app_enums.dart';
import '../../../domain/entities/entities.dart';
import '../../../core/constants/category_constants.dart';
import '../debt/split_expense_sheet.dart';

class EventDetailScreen extends StatefulWidget {
  final LifeEvent event;
  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  List<Map<String, dynamic>> _splitLedger = [];
  bool _splitLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLedger();
  }

  Future<void> _loadLedger() async {
    final fd = widget.event.financialDetail;
    if (fd == null || fd.transactionType != TransactionType.debit) {
      setState(() => _splitLoading = false);
      return;
    }
    final state = Provider.of<AppState>(context, listen: false);
    final ledger = await state.getFullSplitLedger(widget.event.id);
    if (mounted) setState(() { _splitLedger = ledger; _splitLoading = false; });
  }

  Future<void> _openSplitSheet() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SplitExpenseSheet(originalEvent: widget.event),
    );
    if (result == true && mounted) {
      AppToast.show(context, 'Expense split! Debt manager updated.');
      _loadLedger();
    }
  }

  Future<void> _settlePersonDebt(String debtEventId, String personName) async {
    final fd = widget.event.financialDetail;
    final amount = fd?.amount ?? 0;

    final choice = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: AnalysisColors.layer1,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewPadding.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Settle with $personName',
                style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('How would you like to record this settlement?',
                style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 24),
            _settleOption(ctx,
              icon: Icons.auto_awesome_rounded,
              title: 'Settle & Record Payment Received',
              subtitle: 'Marks debt paid + adds a ₹${amount.toStringAsFixed(0)} Income entry on dashboard.',
              color: AnalysisColors.income,
              value: 1,
            ),
            const SizedBox(height: 12),
            _settleOption(ctx,
              icon: Icons.check_circle_outline_rounded,
              title: 'Mark as Settled Only',
              subtitle: 'Marks debt paid and reduces your net expense. No new income entry.',
              color: AnalysisColors.accentPrimary,
              value: 2,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(ctx, 0),
                child: Text('Cancel', style: TextStyle(color: AnalysisColors.textTertiary)),
              ),
            ),
          ],
        ),
      ),
    );

    if (choice != null && choice > 0 && mounted) {
      final recordIncome = choice == 1;
      final state = Provider.of<AppState>(context, listen: false);
      await state.settleEventDebt(debtEventId, recordIncome: recordIncome);
      if (mounted) {
        AppToast.show(context, 'Settled with $personName', type: 'success');
        _loadLedger();
      }
    }
  }

  Future<void> _unsplit() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AnalysisColors.layer2,
        title: Text('Undo Split?', style: TextStyle(color: AnalysisColors.textPrimary)),
        content: Text(
          'This will remove all split shares for this expense. This cannot be undone and is only allowed when no payments have been made.',
          style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Unsplit', style: TextStyle(color: AnalysisColors.expense, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final state = Provider.of<AppState>(context, listen: false);
    final success = await state.unsplitEvent(widget.event.id);
    if (mounted) {
      if (success) {
        AppToast.show(context, 'Split removed successfully.', type: 'success');
        _loadLedger();
      } else {
        AppToast.show(context, 'Cannot unsplit — some shares have already been settled.', type: 'error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fd = widget.event.financialDetail;
    final isExpense = fd?.transactionType == TransactionType.debit;
    final catDef = _findCategory(widget.event.category);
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
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800,
                              color: isExpense ? AnalysisColors.expense : AnalysisColors.income),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              // Split icon — only for expense events
              if (fd != null && fd.transactionType == TransactionType.debit)
                Tooltip(
                  message: _splitLedger.isEmpty ? 'Split Expense' : 'Edit Split',
                  child: IconButton(
                    icon: Icon(
                      _splitLedger.isEmpty ? Icons.call_split_rounded : Icons.edit_note_rounded,
                      color: AnalysisColors.textPrimary,
                    ),
                    onPressed: _openSplitSheet,
                  ),
                ),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expense),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      alignment: Alignment.topCenter,
                      backgroundColor: AnalysisColors.layer2,
                      title: const Text('Delete Event'),
                      content: const Text('This cannot be undone.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text('Delete', style: TextStyle(color: AnalysisColors.expense)),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && context.mounted) {
                    final state = Provider.of<AppState>(context, listen: false);
                    await state.deleteEvent(widget.event.id);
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
                  Text(widget.event.title,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text(widget.event.category,
                      style: TextStyle(fontSize: 14, color: catColor, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 16),

                  // Date & Time
                  _detailCard(children: [
                    _detailRow(Icons.calendar_today_rounded, 'Date',
                        DateFormat('EEEE, d MMMM yyyy').format(widget.event.eventDateTime), AnalysisColors.accentPrimary),
                    _detailRow(Icons.access_time_rounded, 'Time',
                        DateFormat('h:mm a').format(widget.event.eventDateTime), AnalysisColors.accentPurple),
                    _detailRow(Icons.category_rounded, 'Type', widget.event.eventType.label, catColor),
                  ]),
                  const SizedBox(height: 12),

                  // Financial details
                  if (fd != null) ...[
                    _detailCard(children: [
                      _detailRow(Icons.swap_horiz_rounded, 'Transaction', fd.transactionType.label,
                          isExpense ? AnalysisColors.expense : AnalysisColors.income),
                      _detailRow(Icons.payments_rounded, 'Amount', Money.fromRupees(fd.amount).format(),
                          isExpense ? AnalysisColors.expense : AnalysisColors.income),
                      if (fd.paymentPlatform != null)
                        _detailRow(Icons.payment_rounded, 'Platform', fd.paymentPlatform!, AnalysisColors.accentPrimary),
                      if (fd.reimbursedAmount > 0) ...[
                        _detailRow(Icons.undo_rounded, 'Reimbursed',
                            Money.fromRupees(fd.reimbursedAmount).format(), AnalysisColors.income),
                        _detailRow(Icons.account_balance_wallet_rounded, 'Net Cost',
                            Money.fromRupees(fd.netAmount).format(), AnalysisColors.accentTertiary),
                      ],
                    ]),
                    const SizedBox(height: 12),
                  ],

                  // ─── SPLIT & SETTLEMENT PANEL ───
                  if (fd != null && fd.transactionType == TransactionType.debit)
                    _buildSplitPanel(fd),

                  // Notes
                  if (widget.event.notes != null && widget.event.notes!.isNotEmpty) ...[
                    _detailCard(children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(children: [
                          Icon(Icons.notes_rounded, size: 18, color: AnalysisColors.accentPurple),
                          const SizedBox(width: 8),
                          Text('Notes', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                              color: AnalysisColors.textTertiary)),
                        ]),
                      ),
                      Text(widget.event.notes!,
                          style: TextStyle(fontSize: 14, color: AnalysisColors.textPrimary, height: 1.5)),
                    ]),
                    const SizedBox(height: 12),
                  ],

                  // Mood
                  if (widget.event.moodLevel != null)
                    _detailCard(children: [
                      _detailRow(Icons.emoji_emotions_rounded, 'Mood', widget.event.moodLevel!.label,
                          AnalysisColors.catEntertainment),
                    ]),

                  // Metadata
                  const SizedBox(height: 16),
                  Text('Created: ${DateFormat('d MMM yyyy, h:mm a').format(widget.event.createdAt)}',
                      style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
                  if (widget.event.updatedAt != widget.event.createdAt)
                    Text('Updated: ${DateFormat('d MMM yyyy, h:mm a').format(widget.event.updatedAt)}',
                        style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),

                  // Receipt Image
                  if (widget.event.receiptImagePath != null) ...[
                    const SizedBox(height: 24),
                    Text('Attached Receipt',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(
                        File(widget.event.receiptImagePath!),
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AnalysisColors.layer2,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AnalysisColors.divider),
                          ),
                          child: Column(children: [
                            Icon(Icons.image_not_supported_rounded, color: AnalysisColors.textTertiary, size: 40),
                            const SizedBox(height: 8),
                            Text('Image file missing or deleted',
                                style: TextStyle(color: AnalysisColors.textSecondary)),
                          ]),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // SPLIT & SETTLEMENT PANEL
  // ─────────────────────────────────────────────────────────────
  Widget _buildSplitPanel(FinancialDetail fd) {
    if (_splitLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_splitLedger.isEmpty) {
      // No split yet — show a prompt
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: _openSplitSheet,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AnalysisColors.accentPrimary.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AnalysisColors.accentPrimary.withValues(alpha: 0.15)),
            ),
            child: Row(children: [
              Icon(Icons.call_split_rounded, color: AnalysisColors.accentPrimary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Split this Expense',
                      style: TextStyle(color: AnalysisColors.accentPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                  Text('Divide the cost with friends or colleagues',
                      style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 11)),
                ]),
              ),
              Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary),
            ]),
          ),
        ),
      );
    }

    // Has split data — show full panel
    final totalAmount = fd.amount;
    final assignedAmount = _splitLedger.fold<double>(
        0, (sum, r) => sum + ((r['share_amount'] as num?)?.toDouble() ?? 0));
    final yourShare = totalAmount - assignedAmount;
    final hasAnySettled = _splitLedger.any((r) => (r['is_settled'] as int?) == 1);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AnalysisColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
              child: Row(
                children: [
                  Icon(Icons.receipt_long_rounded, size: 18, color: AnalysisColors.accentPrimary),
                  const SizedBox(width: 8),
                  Text('Split & Settlement',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                  const Spacer(),
                  // Edit split button
                  GestureDetector(
                    onTap: _openSplitSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AnalysisColors.accentPrimary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.edit_rounded, size: 12, color: AnalysisColors.accentPrimary),
                        const SizedBox(width: 4),
                        Text('Edit', style: TextStyle(fontSize: 11, color: AnalysisColors.accentPrimary,
                            fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AnalysisColors.divider),

            // Ledger rows
            ..._splitLedger.map((row) => _buildLedgerRow(row)),

            // Your share row
            if (yourShare > 0) ...[
              Divider(height: 1, color: AnalysisColors.divider, indent: 16, endIndent: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: AnalysisColors.accentPrimary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.person_rounded, size: 16, color: AnalysisColors.accentPrimary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('You (Your Share)', style: TextStyle(color: AnalysisColors.textPrimary,
                          fontWeight: FontWeight.w600, fontSize: 13)),
                    ]),
                  ),
                  Text(Money.fromRupees(yourShare).format(),
                      style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                ]),
              ),
            ],

            // Unsplit footer — only if nothing is settled
            if (!hasAnySettled) ...[
              Divider(height: 1, color: AnalysisColors.divider),
              InkWell(
                onTap: _unsplit,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.undo_rounded, size: 14, color: AnalysisColors.expense),
                    const SizedBox(width: 6),
                    Text('Undo Split', style: TextStyle(fontSize: 12, color: AnalysisColors.expense,
                        fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLedgerRow(Map<String, dynamic> row) {
    final personName = row['person_name'] as String? ?? '?';
    final shareAmount = (row['share_amount'] as num?)?.toDouble() ?? 0;
    final isSettled = (row['is_settled'] as int?) == 1;
    final debtEventId = row['debt_event_id'] as String?;
    final settledAt = row['settled_at'] != null
        ? DateTime.fromMillisecondsSinceEpoch(row['settled_at'] as int)
        : null;
    final incomeTitle = row['income_title'] as String?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: isSettled
                      ? AnalysisColors.income.withValues(alpha: 0.15)
                      : AnalysisColors.expense.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSettled ? Icons.check_rounded : Icons.hourglass_top_rounded,
                  size: 16,
                  color: isSettled ? AnalysisColors.income : AnalysisColors.expense,
                ),
              ),
              const SizedBox(width: 10),
              // Name + status
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(personName,
                      style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                  if (isSettled && settledAt != null)
                    Text('Settled ${DateFormat('d MMM yyyy').format(settledAt)}',
                        style: TextStyle(color: AnalysisColors.income, fontSize: 11))
                  else
                    Text('Pending', style: TextStyle(color: AnalysisColors.expense, fontSize: 11)),
                ]),
              ),
              // Amount
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(Money.fromRupees(shareAmount).format(),
                    style: TextStyle(
                      color: isSettled ? AnalysisColors.textSecondary : AnalysisColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      decoration: isSettled ? TextDecoration.lineThrough : null,
                    )),
                if (isSettled)
                  Text('Paid', style: TextStyle(color: AnalysisColors.income, fontSize: 10,
                      fontWeight: FontWeight.w600)),
              ]),
            ],
          ),
        ),
        // Income traceability pill (if income was recorded for this settlement)
        if (isSettled && incomeTitle != null)
          Padding(
            padding: const EdgeInsets.only(left: 58, bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AnalysisColors.income.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.arrow_outward_rounded, size: 10, color: AnalysisColors.income),
                const SizedBox(width: 4),
                Text('Income recorded', style: TextStyle(fontSize: 10, color: AnalysisColors.income,
                    fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        // Settle Now button (only for unsettled rows with a debt event)
        if (!isSettled && debtEventId != null)
          Padding(
            padding: const EdgeInsets.only(left: 58, right: 16, bottom: 10),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _settlePersonDebt(debtEventId, personName),
                icon: const Icon(Icons.check_circle_outline_rounded, size: 14),
                label: Text('Settle $personName\'s Share',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AnalysisColors.income.withValues(alpha: 0.15),
                  foregroundColor: AnalysisColors.income,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ),
        Divider(height: 1, color: AnalysisColors.divider, indent: 16, endIndent: 16),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────────
  Widget _settleOption(BuildContext ctx, {required IconData icon, required String title,
        required String subtitle, required Color color, required int value}) {
    return InkWell(
      onTap: () => Navigator.pop(ctx, value),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(color: AnalysisColors.textPrimary,
                  fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 11)),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary, size: 20),
        ]),
      ),
    );
  }

  Widget _detailCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Text('$label: ', style: TextStyle(fontSize: 13, color: AnalysisColors.textTertiary)),
        Expanded(child: Text(value,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary))),
      ]),
    );
  }

  CategoryDef? _findCategory(String path) {
    for (final cat in CategoryConstants.defaultCategories.reversed) {
      if (path.contains(cat.name)) return cat;
    }
    return null;
  }
}
