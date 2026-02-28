import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';

class BillReminderScreen extends StatelessWidget {
  const BillReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        backgroundColor: AnalysisColors.layer0,
        title: Text('Bill Reminders'),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded),
            tooltip: 'Add bill reminder',
            onPressed: () => _showBillDialog(context),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final bills = state.billReminders;
          if (bills.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: AnalysisColors.accentPrimary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(Icons.notifications_active_rounded, size: 40, color: AnalysisColors.accentPrimary),
                  ),
                  SizedBox(height: 16),
                  Text('No Reminders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                  SizedBox(height: 8),
                  Text('Add recurring bills and\nnever miss a payment', style: TextStyle(color: AnalysisColors.textTertiary, height: 1.5), textAlign: TextAlign.center),
                  SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showBillDialog(context),
                    icon: Icon(Icons.add_rounded),
                    label: Text('Add Reminder'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AnalysisColors.accentPrimary,
                      foregroundColor: AnalysisColors.textPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    ),
                  ),
                ],
              ),
            );
          }

          final now = DateTime.now();
          final today = now.day;

          // Separate overdue vs upcoming
          final overdue = <Map<String, dynamic>>[];
          final upcoming = <Map<String, dynamic>>[];
          final paid = <Map<String, dynamic>>[];

          for (final b in bills) {
            final lastPaidMs = b['last_paid_at'] as int?;
            final dueDay = b['due_day'] as int;
            final isPaidThisMonth = lastPaidMs != null &&
                DateTime.fromMillisecondsSinceEpoch(lastPaidMs).month == now.month &&
                DateTime.fromMillisecondsSinceEpoch(lastPaidMs).year == now.year;

            if (isPaidThisMonth) {
              paid.add(b);
            } else if (dueDay < today) {
              overdue.add(b);
            } else {
              upcoming.add(b);
            }
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              // Summary card
              _buildSummaryCard(bills, overdue.length, paid.length),
              SizedBox(height: 20),

              if (overdue.isNotEmpty) ...[
                _sectionLabel('OVERDUE', AnalysisColors.expense, Icons.warning_amber_rounded),
                ...overdue.map((b) => _buildBillCard(context, b, isOverdue: true)),
                SizedBox(height: 16),
              ],
              if (upcoming.isNotEmpty) ...[
                _sectionLabel('UPCOMING', AnalysisColors.accentPrimary, Icons.calendar_today_rounded),
                ...upcoming.map((b) => _buildBillCard(context, b)),
                SizedBox(height: 16),
              ],
              if (paid.isNotEmpty) ...[
                _sectionLabel('PAID THIS MONTH', AnalysisColors.income, Icons.check_circle_outline_rounded),
                ...paid.map((b) => _buildBillCard(context, b, isPaid: true)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(List<Map<String, dynamic>> bills, int overdueCount, int paidCount) {
    double totalMonthly = 0;
    for (final b in bills) {
      totalMonthly += (b['amount'] as num).toDouble();
    }
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AnalysisColors.accentPrimary.withValues(alpha: 0.2), AnalysisColors.layer2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AnalysisColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Monthly Bills', style: TextStyle(fontSize: 12, color: AnalysisColors.textTertiary)),
                SizedBox(height: 4),
                Text('₹${_fmt(totalMonthly)}', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AnalysisColors.textPrimary)),
              ],
            ),
          ),
          Column(
            children: [
              _miniStat('${bills.length}', 'Total', AnalysisColors.accentPrimary),
              SizedBox(height: 8),
              _miniStat('$overdueCount', 'Overdue', overdueCount > 0 ? AnalysisColors.expense : AnalysisColors.textTertiary),
              SizedBox(height: 8),
              _miniStat('$paidCount', 'Paid', AnalysisColors.income),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String value, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        SizedBox(width: 6),
        Text('$value $label', style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _sectionLabel(String text, Color color, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color, letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _buildBillCard(BuildContext context, Map<String, dynamic> bill, {bool isOverdue = false, bool isPaid = false}) {
    final id = bill['id'] as String;
    final title = bill['title'] as String;
    final amount = (bill['amount'] as num).toDouble();
    final dueDay = bill['due_day'] as int;
    final category = bill['category'] as String;
    final notes = bill['notes'] as String?;

    final borderColor = isOverdue
        ? AnalysisColors.expense.withValues(alpha: 0.6)
        : isPaid
            ? AnalysisColors.income.withValues(alpha: 0.4)
            : AnalysisColors.divider;

    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: (isOverdue ? AnalysisColors.expense : AnalysisColors.accentPrimary).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _categoryIcon(category),
                color: isOverdue ? AnalysisColors.expense : AnalysisColors.accentPrimary,
                size: 22,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                    if (isPaid) ...[
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AnalysisColors.income.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('PAID', style: TextStyle(fontSize: 9, color: AnalysisColors.income, fontWeight: FontWeight.w800)),
                      ),
                    ],
                    if (isOverdue) ...[
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AnalysisColors.expense.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('OVERDUE', style: TextStyle(fontSize: 9, color: AnalysisColors.expense, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ]),
                  SizedBox(height: 2),
                  Text(
                    'Due on ${_ordinal(dueDay)} of every month${notes != null && notes.isNotEmpty ? '  \u00b7  $notes' : ''}',
                    style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹${_fmt(amount)}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AnalysisColors.textPrimary)),
                SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isPaid)
                      GestureDetector(
                        onTap: () => showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AnalysisColors.layer1,
                            title: Text('Mark as Paid?'),
                            content: Text('Mark "$title" (₹${_fmt(amount)}) as paid for this month?',
                                style: TextStyle(color: AnalysisColors.textSecondary)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text('Cancel', style: TextStyle(color: AnalysisColors.textTertiary)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.income),
                                onPressed: () {
                                  Provider.of<AppState>(context, listen: false).markBillPaid(id);
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text('"$title" marked as paid ✓'),
                                    backgroundColor: AnalysisColors.income,
                                    behavior: SnackBarBehavior.floating,
                                    margin: EdgeInsets.fromLTRB(16, 0, 16, 100),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    duration: Duration(seconds: 2),
                                  ));
                                },
                                child: Text('Mark Paid'),
                              ),
                            ],
                          ),
                        ),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AnalysisColors.income.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('Pay', style: TextStyle(fontSize: 11, color: AnalysisColors.income, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    SizedBox(width: 4),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      color: AnalysisColors.layer2,
                      onSelected: (v) {
                        if (v == 'edit') _showBillDialog(context, existing: bill);
                        if (v == 'delete') showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AnalysisColors.layer1,
                            title: Text('Delete Bill?'),
                            content: Text('Delete "$title" permanently? This cannot be undone.',
                                style: TextStyle(color: AnalysisColors.textSecondary)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text('Cancel', style: TextStyle(color: AnalysisColors.textTertiary)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.expense),
                                onPressed: () {
                                  Provider.of<AppState>(context, listen: false).deleteBillReminder(id);
                                  Navigator.pop(ctx);
                                },
                                child: Text('Delete', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        );
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AnalysisColors.expense))),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'rent': return Icons.home_rounded;
      case 'electricity': return Icons.bolt_rounded;
      case 'water': return Icons.water_drop_rounded;
      case 'internet': return Icons.wifi_rounded;
      case 'phone': return Icons.phone_android_rounded;
      case 'insurance': return Icons.shield_rounded;
      case 'emi': return Icons.account_balance_rounded;
      case 'subscription': return Icons.subscriptions_rounded;
      default: return Icons.receipt_long_rounded;
    }
  }

  void _showBillDialog(BuildContext context, {Map<String, dynamic>? existing}) {
    final titleCtrl = TextEditingController(text: existing?['title'] as String? ?? '');
    final amountCtrl = TextEditingController(text: existing != null ? (existing['amount'] as num).toDouble().toStringAsFixed(0) : '');
    final dueDayCtrl = TextEditingController(text: existing != null ? (existing['due_day'] as int).toString() : '');
    final notesCtrl = TextEditingController(text: existing?['notes'] as String? ?? '');
    String selectedCategory = existing?['category'] as String? ?? 'Bills';
    final isEdit = existing != null;

    const categories = ['Bills', 'Rent', 'Electricity', 'Water', 'Internet', 'Phone', 'Insurance', 'EMI', 'Subscription', 'Other'];

    showModalBottomSheet(
      context: context,
      backgroundColor: AnalysisColors.layer3,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        String _errorMsg = '';
        return StatefulBuilder(
          builder: (ctx, setModal) => Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isEdit ? 'Edit Reminder' : 'New Bill Reminder',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                SizedBox(height: 20),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  decoration: InputDecoration(labelText: 'Bill Name', hintText: 'e.g., Netflix, Rent, WiFi'),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(labelText: 'Amount (₹)', prefixText: '₹ '),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: dueDayCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  decoration: InputDecoration(labelText: 'Due Day (1-31)', hintText: 'e.g., 5'),
                ),
                SizedBox(height: 16),
                Text('Category', style: TextStyle(fontSize: 12, color: AnalysisColors.textTertiary)),
                SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: categories.map((c) => ChoiceChip(
                    label: Text(c, style: TextStyle(fontSize: 12)),
                    selected: selectedCategory == c,
                    onSelected: (s) => setModal(() => selectedCategory = c),
                    selectedColor: AnalysisColors.accentPrimary.withValues(alpha: 0.2),
                    backgroundColor: AnalysisColors.layer2,
                    labelStyle: TextStyle(color: selectedCategory == c ? AnalysisColors.accentPrimary : AnalysisColors.textTertiary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    side: BorderSide(color: selectedCategory == c ? AnalysisColors.accentPrimary : AnalysisColors.divider),
                  )).toList(),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: notesCtrl,
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  decoration: InputDecoration(labelText: 'Notes (optional)'),
                ),
                SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AnalysisColors.accentPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      final title = titleCtrl.text.trim();
                      final amount = double.tryParse(amountCtrl.text);
                      final dueDay = int.tryParse(dueDayCtrl.text);
                      String err = '';
                      if (title.isEmpty) err = 'Bill name is required.';
                      else if (amount == null || amount <= 0) err = 'Enter a valid amount greater than 0.';
                      else if (dueDay == null || dueDay < 1 || dueDay > 31) err = 'Enter a valid due day between 1 and 31.';
                      if (err.isNotEmpty) { setModal(() => _errorMsg = err); return; }
                      await Provider.of<AppState>(ctx, listen: false).saveBillReminder(
                        id: existing?['id'] as String?,
                        title: title,
                        amount: amount!,
                        category: selectedCategory,
                        dueDay: dueDay!,
                        notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(isEdit ? 'Save Changes' : 'Add Reminder',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                  ),
                ),
                if (_errorMsg.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(children: [
                      Icon(Icons.error_outline, color: AnalysisColors.expense, size: 16),
                      SizedBox(width: 6),
                      Expanded(child: Text(_errorMsg, style: TextStyle(color: AnalysisColors.expense, fontSize: 12))),
                    ]),
                  ),
                SizedBox(height: 8),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }

  String _ordinal(int day) {
    if (day >= 11 && day <= 13) return '${day}th';
    switch (day % 10) {
      case 1: return '${day}st';
      case 2: return '${day}nd';
      case 3: return '${day}rd';
      default: return '${day}th';
    }
  }
}
