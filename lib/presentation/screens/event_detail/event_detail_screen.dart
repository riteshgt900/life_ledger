import 'dart:io';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:life_ledger/core/utils/app_toast.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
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
  late LifeEvent _event;
  late bool _isFlagged;
  late List<String> _tags;
  final TextEditingController _tagCtrl = TextEditingController();
  static const List<String> _paymentMethodOptions = [
    'Cash',
    'UPI',
    'Card',
    'Bank',
    'EMI',
  ];

  @override
  void initState() {
    super.initState();
    _event = widget.event;
    _isFlagged = _event.isFlagged;
    _tags = List<String>.from(_event.tags);
    _loadLedger();
  }

  @override
  void dispose() {
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLedger() async {
    final fd = _event.financialDetail;
    if (fd == null || fd.transactionType != TransactionType.debit) {
      setState(() => _splitLoading = false);
      return;
    }
    final state = Provider.of<AppState>(context, listen: false);
    final ledger = await state.getFullSplitLedger(_event.id);
    if (mounted) {
      setState(() {
        _splitLedger = ledger;
        _splitLoading = false;
      });
    }
  }

  Future<void> _reloadEvent() async {
    final state = Provider.of<AppState>(context, listen: false);
    final refreshed = await state.getEventById(_event.id);
    if (refreshed != null && mounted) {
      setState(() {
        _event = refreshed;
        _isFlagged = refreshed.isFlagged;
        _tags = List<String>.from(refreshed.tags);
      });
    }
    await _loadLedger();
  }

  Future<void> _openSplitSheet() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SplitExpenseSheet(originalEvent: _event),
    );
    if (result == true && mounted) {
      AppToast.show(context, 'Expense split! Debt manager updated.');
      await _reloadEvent();
    }
  }

  Future<void> _settlePersonDebt(String debtEventId, String personName) async {
    final fd = _event.financialDetail;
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
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(ctx).viewPadding.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settle with $personName',
              style: TextStyle(
                color: AnalysisColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'How would you like to record this settlement?',
              style: TextStyle(
                color: AnalysisColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            _settleOption(
              ctx,
              icon: Icons.auto_awesome_rounded,
              title: 'Settle & Record Payment Received',
              subtitle:
                  'Marks debt paid + adds an INR ${amount.toStringAsFixed(0)} income entry on dashboard.',
              color: AnalysisColors.income,
              value: 1,
            ),
            const SizedBox(height: 12),
            _settleOption(
              ctx,
              icon: Icons.check_circle_outline_rounded,
              title: 'Mark as Settled Only',
              subtitle:
                  'Marks debt paid and reduces your net expense. No new income entry.',
              color: AnalysisColors.accentPrimary,
              value: 2,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(ctx, 0),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: AnalysisColors.textTertiary),
                ),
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
        await _reloadEvent();
      }
    }
  }

  Future<void> _unsplit() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AnalysisColors.layer2,
        title: Text(
          'Undo Split?',
          style: TextStyle(color: AnalysisColors.textPrimary),
        ),
        content: Text(
          'This will remove all split shares for this expense. This cannot be undone and is only allowed when no payments have been made.',
          style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Unsplit',
              style: TextStyle(
                color: AnalysisColors.expense,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final state = Provider.of<AppState>(context, listen: false);
    final success = await state.unsplitEvent(_event.id);
    if (mounted) {
      if (success) {
        AppToast.show(context, 'Split removed successfully.', type: 'success');
        await _reloadEvent();
      } else {
        AppToast.show(
          context,
          'Cannot unsplit — some shares have already been settled.',
          type: 'error',
        );
      }
    }
  }

  Future<void> _openEditSheet() async {
    final fd = _event.financialDetail;
    final titleCtrl = TextEditingController(text: _event.title);
    final notesCtrl = TextEditingController(text: _event.notes ?? '');
    final amountCtrl = TextEditingController(
      text: fd != null
          ? (fd.amount == fd.amount.roundToDouble()
                ? fd.amount.toStringAsFixed(0)
                : fd.amount.toStringAsFixed(2))
          : '',
    );

    final categoryPaths =
        CategoryConstants.defaultCategories
            .map((c) => c.fullPath)
            .toSet()
            .toList()
          ..sort();
    if (!categoryPaths.contains(_event.category)) {
      categoryPaths.insert(0, _event.category);
    }

    String selectedCategory = _event.category;
    DateTime selectedDateTime = _event.eventDateTime;
    String selectedPayment =
        fd?.paymentPlatform ?? fd?.paymentMethod ?? _paymentMethodOptions.first;
    bool isSaving = false;

    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AnalysisColors.layer1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          Future<void> pickDate() async {
            final picked = await showDatePicker(
              context: ctx,
              initialDate: selectedDateTime,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              setSheetState(() {
                selectedDateTime = DateTime(
                  picked.year,
                  picked.month,
                  picked.day,
                  selectedDateTime.hour,
                  selectedDateTime.minute,
                );
              });
            }
          }

          Future<void> pickTime() async {
            final picked = await showTimePicker(
              context: ctx,
              initialTime: TimeOfDay.fromDateTime(selectedDateTime),
            );
            if (picked != null) {
              setSheetState(() {
                selectedDateTime = DateTime(
                  selectedDateTime.year,
                  selectedDateTime.month,
                  selectedDateTime.day,
                  picked.hour,
                  picked.minute,
                );
              });
            }
          }

          Future<void> submitEdit() async {
            if (isSaving) return;
            final title = titleCtrl.text.trim();
            if (title.isEmpty) {
              AppToast.show(context, 'Title is required', type: 'info');
              return;
            }

            double? parsedAmount;
            if (fd != null) {
              parsedAmount = double.tryParse(amountCtrl.text.trim());
              if (parsedAmount == null || parsedAmount <= 0) {
                AppToast.show(context, 'Enter a valid amount', type: 'info');
                return;
              }
            }

            setSheetState(() => isSaving = true);
            try {
              final state = Provider.of<AppState>(context, listen: false);
              final updatedEvent = _event.copyWith(
                title: title,
                category: selectedCategory,
                notes: notesCtrl.text.trim().isEmpty
                    ? null
                    : notesCtrl.text.trim(),
                eventDateTime: selectedDateTime,
                tags: _tags,
                isFlagged: _isFlagged,
              );

              FinancialDetail? updatedFinancial;
              if (fd != null && parsedAmount != null) {
                updatedFinancial = FinancialDetail(
                  id: fd.id,
                  eventId: fd.eventId,
                  amount: parsedAmount,
                  currency: fd.currency,
                  transactionType: fd.transactionType,
                  paymentMethod: fd.paymentMethod,
                  paymentPlatform: selectedPayment,
                  accountId: fd.accountId,
                  toAccountId: fd.toAccountId,
                  forPersonId: fd.forPersonId,
                  isReimbursable: fd.isReimbursable,
                  isReimbursed: fd.isReimbursed,
                  reimbursedAmount: fd.reimbursedAmount,
                  reimbursedBy: fd.reimbursedBy,
                  linkedEventId: fd.linkedEventId,
                  isTaxRelevant: fd.isTaxRelevant,
                  taxCategory: fd.taxCategory,
                );
              }

              await state.updateEventWithFinancial(
                updatedEvent,
                financialDetail: updatedFinancial,
              );
              if (ctx.mounted) Navigator.pop(ctx, true);
            } catch (_) {
              if (mounted) {
                AppToast.show(context, 'Failed to update entry', type: 'error');
              }
              if (ctx.mounted) {
                setSheetState(() => isSaving = false);
              }
            }
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Entry',
                    style: TextStyle(
                      color: AnalysisColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    style: TextStyle(color: AnalysisColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Title',
                      labelStyle: TextStyle(
                        color: AnalysisColors.textSecondary,
                      ),
                      filled: true,
                      fillColor: AnalysisColors.layer2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    isExpanded: true,
                    dropdownColor: AnalysisColors.layer2,
                    items: categoryPaths
                        .map(
                          (path) => DropdownMenuItem<String>(
                            value: path,
                            child: Text(
                              path,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AnalysisColors.textPrimary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => selectedCategory = value);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Category',
                      labelStyle: TextStyle(
                        color: AnalysisColors.textSecondary,
                      ),
                      filled: true,
                      fillColor: AnalysisColors.layer2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  if (fd != null) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(color: AnalysisColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        labelStyle: TextStyle(
                          color: AnalysisColors.textSecondary,
                        ),
                        filled: true,
                        fillColor: AnalysisColors.layer2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedPayment,
                      dropdownColor: AnalysisColors.layer2,
                      items: _paymentMethodOptions
                          .map(
                            (method) => DropdownMenuItem<String>(
                              value: method,
                              child: Text(
                                method,
                                style: TextStyle(
                                  color: AnalysisColors.textPrimary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => selectedPayment = value);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Payment method',
                        labelStyle: TextStyle(
                          color: AnalysisColors.textSecondary,
                        ),
                        filled: true,
                        fillColor: AnalysisColors.layer2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: pickDate,
                          icon: const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                          ),
                          label: Text(
                            DateFormat('d MMM yyyy').format(selectedDateTime),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: pickTime,
                          icon: const Icon(Icons.access_time_rounded, size: 16),
                          label: Text(
                            DateFormat('h:mm a').format(selectedDateTime),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    minLines: 2,
                    maxLines: 4,
                    style: TextStyle(color: AnalysisColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Notes',
                      labelStyle: TextStyle(
                        color: AnalysisColors.textSecondary,
                      ),
                      filled: true,
                      fillColor: AnalysisColors.layer2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : submitEdit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AnalysisColors.accentPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Save changes'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    titleCtrl.dispose();
    notesCtrl.dispose();
    amountCtrl.dispose();

    if (updated == true) {
      if (!mounted) return;
      await _reloadEvent();
      if (!mounted) return;
      AppToast.show(context, 'Entry updated', type: 'success');
    }
  }

  @override
  Widget build(BuildContext context) {
    final fd = _event.financialDetail;
    final isExpense = fd?.transactionType == TransactionType.debit;
    final catDef = _findCategory(_event.category);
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
                    colors: [
                      catColor.withValues(alpha: 0.2),
                      AnalysisColors.layer0,
                    ],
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
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: isExpense
                                ? AnalysisColors.expense
                                : AnalysisColors.income,
                          ),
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
                  message: _splitLedger.isEmpty
                      ? 'Split Expense'
                      : 'Edit Split',
                  child: IconButton(
                    icon: Icon(
                      _splitLedger.isEmpty
                          ? Icons.call_split_rounded
                          : Icons.edit_note_rounded,
                      color: AnalysisColors.textPrimary,
                    ),
                    onPressed: _openSplitSheet,
                  ),
                ),
              IconButton(
                icon: Icon(
                  Icons.edit_rounded,
                  color: AnalysisColors.textPrimary,
                ),
                onPressed: _openEditSheet,
              ),
              // Flag / Starred
              IconButton(
                icon: Icon(
                  _isFlagged ? Icons.flag_rounded : Icons.flag_outlined,
                  color: _isFlagged
                      ? Colors.amber
                      : AnalysisColors.textTertiary,
                ),
                onPressed: () async {
                  final newVal = !_isFlagged;
                  setState(() => _isFlagged = newVal);
                  await Provider.of<AppState>(
                    context,
                    listen: false,
                  ).toggleEventFlag(_event.id, newVal);
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: AnalysisColors.expense,
                ),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      alignment: Alignment.topCenter,
                      backgroundColor: AnalysisColors.layer2,
                      title: const Text('Delete Event'),
                      content: const Text('This cannot be undone.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(
                            'Delete',
                            style: TextStyle(color: AnalysisColors.expense),
                          ),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true && context.mounted) {
                    final state = Provider.of<AppState>(context, listen: false);
                    await state.deleteEvent(_event.id);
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
                  Text(
                    _event.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AnalysisColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _event.category,
                    style: TextStyle(
                      fontSize: 14,
                      color: catColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Date & Time
                  _detailCard(
                    children: [
                      _detailRow(
                        Icons.calendar_today_rounded,
                        'Date',
                        DateFormat(
                          'EEEE, d MMMM yyyy',
                        ).format(_event.eventDateTime),
                        AnalysisColors.accentPrimary,
                      ),
                      _detailRow(
                        Icons.access_time_rounded,
                        'Time',
                        DateFormat('h:mm a').format(_event.eventDateTime),
                        AnalysisColors.accentPurple,
                      ),
                      _detailRow(
                        Icons.category_rounded,
                        'Type',
                        _event.eventType.label,
                        catColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Financial details
                  if (fd != null) ...[
                    _detailCard(
                      children: [
                        _detailRow(
                          Icons.swap_horiz_rounded,
                          'Transaction',
                          fd.transactionType.label,
                          isExpense
                              ? AnalysisColors.expense
                              : AnalysisColors.income,
                        ),
                        _detailRow(
                          Icons.payments_rounded,
                          'Amount',
                          Money.fromRupees(fd.amount).format(),
                          isExpense
                              ? AnalysisColors.expense
                              : AnalysisColors.income,
                        ),
                        if (fd.paymentPlatform != null)
                          _detailRow(
                            Icons.payment_rounded,
                            'Platform',
                            fd.paymentPlatform!,
                            AnalysisColors.accentPrimary,
                          ),
                        if (fd.reimbursedAmount > 0) ...[
                          _detailRow(
                            Icons.undo_rounded,
                            'Reimbursed',
                            Money.fromRupees(fd.reimbursedAmount).format(),
                            AnalysisColors.income,
                          ),
                          _detailRow(
                            Icons.account_balance_wallet_rounded,
                            'Net Cost',
                            Money.fromRupees(fd.netAmount).format(),
                            AnalysisColors.accentTertiary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],

                  // --- SPLIT & SETTLEMENT PANEL ---
                  if (fd != null && fd.transactionType == TransactionType.debit)
                    _buildSplitPanel(fd),

                  // --- BUDGET IMPACT PANEL ---
                  if (fd != null && fd.transactionType == TransactionType.debit)
                    _buildBudgetImpact(fd),

                  // --- FINANCE INTELLIGENCE ---
                  if (fd != null) _buildFinanceIntelligence(fd),

                  // --- TAGS PANEL ---
                  _buildTagsPanel(),

                  // --- QUICK ACTIONS ---
                  _buildQuickActions(),

                  // Notes
                  if (_event.notes != null && _event.notes!.isNotEmpty) ...[
                    _detailCard(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.notes_rounded,
                                size: 18,
                                color: AnalysisColors.accentPurple,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Notes',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AnalysisColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _event.notes!,
                          style: TextStyle(
                            fontSize: 14,
                            color: AnalysisColors.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Mood
                  if (_event.moodLevel != null)
                    _detailCard(
                      children: [
                        _detailRow(
                          Icons.emoji_emotions_rounded,
                          'Mood',
                          _event.moodLevel!.label,
                          AnalysisColors.catEntertainment,
                        ),
                      ],
                    ),

                  // Metadata
                  const SizedBox(height: 16),
                  Text(
                    'Created: ${DateFormat('d MMM yyyy, h:mm a').format(_event.createdAt)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: AnalysisColors.textTertiary,
                    ),
                  ),
                  if (_event.updatedAt != _event.createdAt)
                    Text(
                      'Updated: ${DateFormat('d MMM yyyy, h:mm a').format(_event.updatedAt)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AnalysisColors.textTertiary,
                      ),
                    ),

                  // Receipt Image
                  if (_event.receiptImagePath != null) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Attached Receipt',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AnalysisColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(
                        File(_event.receiptImagePath!),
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
                          child: Column(
                            children: [
                              Icon(
                                Icons.image_not_supported_rounded,
                                color: AnalysisColors.textTertiary,
                                size: 40,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Image file missing or deleted',
                                style: TextStyle(
                                  color: AnalysisColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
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

  // -------------------------------------------------------------
  // BUDGET IMPACT PANEL
  // -------------------------------------------------------------
  Widget _buildBudgetImpact(FinancialDetail fd) {
    final state = Provider.of<AppState>(context, listen: false);
    final budgets = state.budgets;
    final spentMap = state.monthlySpentByCategory;

    // Find a matching budget for this event's category (matches exact or parent)
    final catPath = _event.category;
    Map<String, dynamic>? matchedBudget;
    for (final b in budgets) {
      final bCat = b['category'] as String;
      if (catPath == bCat ||
          catPath.startsWith('$bCat > ') ||
          catPath.contains(bCat)) {
        matchedBudget = b;
        break;
      }
    }

    if (matchedBudget == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AnalysisColors.layer2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AnalysisColors.divider),
          ),
          child: Row(
            children: [
              Icon(
                Icons.bar_chart_rounded,
                size: 16,
                color: AnalysisColors.textTertiary,
              ),
              const SizedBox(width: 10),
              Text(
                'No budget set for $catPath',
                style: TextStyle(
                  color: AnalysisColors.textTertiary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final budgetLimit = (matchedBudget['amount'] as num).toDouble();
    final bCat = matchedBudget['category'] as String;
    double totalSpent = 0;
    for (final entry in spentMap.entries) {
      if (entry.key == bCat || entry.key.startsWith('$bCat > ')) {
        totalSpent += entry.value;
      }
    }

    final pct = budgetLimit > 0
        ? (totalSpent / budgetLimit).clamp(0.0, 1.0)
        : 0.0;
    final thisExpensePct = budgetLimit > 0
        ? (fd.amount / budgetLimit).clamp(0.0, 1.0)
        : 0.0;
    final barColor = pct < 0.7
        ? const Color(0xFF00C853)
        : pct < 0.9
        ? Colors.amber
        : AnalysisColors.expense;
    final fmt = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '?',
      decimalDigits: 0,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AnalysisColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  size: 16,
                  color: AnalysisColors.accentPrimary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Budget Impact',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AnalysisColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${(pct * 100).toStringAsFixed(0)}% used',
                  style: TextStyle(
                    fontSize: 11,
                    color: barColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Stack(
                children: [
                  Container(
                    height: 8,
                    width: double.infinity,
                    color: AnalysisColors.layer3,
                  ),
                  FractionallySizedBox(
                    widthFactor: pct,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${fmt.format(totalSpent)} spent of ${fmt.format(budgetLimit)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: AnalysisColors.textSecondary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: barColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'This: ${fmt.format(fd.amount)} (${(thisExpensePct * 100).toStringAsFixed(0)}%)',
                    style: TextStyle(
                      fontSize: 10,
                      color: barColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinanceIntelligence(FinancialDetail fd) {
    final state = Provider.of<AppState>(context, listen: false);
    final events = state.allEvents.where((e) {
      final f = e.financialDetail;
      if (f == null) return false;
      if (f.transactionType != fd.transactionType) return false;
      return !e.isDeleted;
    }).toList();

    double monthTotal = 0;
    double dayTotal = 0;
    double categoryMonthTotal = 0;
    for (final e in events) {
      final f = e.financialDetail!;
      final sameMonth =
          e.eventDateTime.year == _event.eventDateTime.year &&
          e.eventDateTime.month == _event.eventDateTime.month;
      final sameDay =
          sameMonth && e.eventDateTime.day == _event.eventDateTime.day;
      if (sameMonth) {
        monthTotal += f.amount;
        if (e.category == _event.category) {
          categoryMonthTotal += f.amount;
        }
      }
      if (sameDay) {
        dayTotal += f.amount;
      }
    }

    if (monthTotal <= 0) return const SizedBox.shrink();

    final typeLabel = fd.transactionType == TransactionType.debit
        ? 'expense'
        : 'income';
    final monthShare = (fd.amount / monthTotal * 100).clamp(0.0, 100.0);
    final dayShare = dayTotal > 0
        ? (fd.amount / dayTotal * 100).clamp(0.0, 100.0)
        : 0.0;
    final categoryShare = categoryMonthTotal > 0
        ? (fd.amount / categoryMonthTotal * 100).clamp(0.0, 100.0)
        : 0.0;

    final primary = fd.transactionType == TransactionType.debit
        ? AnalysisColors.expense
        : AnalysisColors.income;
    final fmt = NumberFormat.currency(
      locale: 'en_IN',
      symbol: 'INR ',
      decimalDigits: 0,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AnalysisColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.insights_rounded, size: 16, color: primary),
                const SizedBox(width: 8),
                Text(
                  'Finance Intelligence',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AnalysisColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _intelRow(
              'Share of month $typeLabel',
              '${monthShare.toStringAsFixed(1)}%',
            ),
            _intelRow(
              'Share of day $typeLabel',
              '${dayShare.toStringAsFixed(1)}%',
            ),
            _intelRow(
              'Share of category this month',
              '${categoryShare.toStringAsFixed(1)}%',
            ),
            const SizedBox(height: 6),
            Text(
              'Month total: ${fmt.format(monthTotal)}  ·  Category total: ${fmt.format(categoryMonthTotal)}',
              style: TextStyle(
                fontSize: 11,
                color: AnalysisColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _intelRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: AnalysisColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AnalysisColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // TAGS PANEL
  // -------------------------------------------------------------
  Widget _buildTagsPanel() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AnalysisColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.label_rounded,
                  size: 16,
                  color: AnalysisColors.accentPurple,
                ),
                const SizedBox(width: 8),
                Text(
                  'Tags',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AnalysisColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ..._tags.map(
                  (tag) => Chip(
                    label: Text(
                      '#$tag',
                      style: TextStyle(
                        fontSize: 11,
                        color: AnalysisColors.accentPurple,
                      ),
                    ),
                    backgroundColor: AnalysisColors.accentPurple.withValues(
                      alpha: 0.1,
                    ),
                    side: BorderSide(
                      color: AnalysisColors.accentPurple.withValues(alpha: 0.2),
                    ),
                    deleteIcon: Icon(
                      Icons.close,
                      size: 12,
                      color: AnalysisColors.textTertiary,
                    ),
                    onDeleted: () async {
                      final newTags = List<String>.from(_tags)..remove(tag);
                      setState(() => _tags = newTags);
                      await Provider.of<AppState>(
                        context,
                        listen: false,
                      ).updateEventTags(_event.id, newTags);
                    },
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                ),
                // Add tag input
                SizedBox(
                  width: 100,
                  height: 30,
                  child: TextField(
                    controller: _tagCtrl,
                    style: TextStyle(
                      fontSize: 11,
                      color: AnalysisColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: '+ add tag',
                      hintStyle: TextStyle(
                        color: AnalysisColors.textTertiary,
                        fontSize: 11,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    onSubmitted: (val) async {
                      final trimmed = val.trim().toLowerCase().replaceAll(
                        ' ',
                        '_',
                      );
                      if (trimmed.isNotEmpty && !_tags.contains(trimmed)) {
                        final newTags = [..._tags, trimmed];
                        _tagCtrl.clear();
                        setState(() => _tags = newTags);
                        await Provider.of<AppState>(
                          context,
                          listen: false,
                        ).updateEventTags(_event.id, newTags);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // QUICK ACTIONS ROW
  // -------------------------------------------------------------
  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Duplicate
          Expanded(
            child: _quickActionBtn(
              icon: Icons.copy_all_rounded,
              label: 'Duplicate',
              color: AnalysisColors.accentPrimary,
              onTap: () {
                final e = _event;
                final fd = e.financialDetail;
                // Show bottom sheet confirming duplicate
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (ctx) => Container(
                    decoration: BoxDecoration(
                      color: AnalysisColors.layer1,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    padding: EdgeInsets.only(
                      left: 24,
                      right: 24,
                      top: 24,
                      bottom: MediaQuery.of(ctx).viewPadding.bottom + 24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.copy_all_rounded,
                          color: AnalysisColors.accentPrimary,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Duplicate Entry',
                          style: TextStyle(
                            color: AnalysisColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'A copy of "${e.title}" (${fd != null ? Money.fromRupees(fd.amount).format() : ""}) will be added as a new entry for today.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AnalysisColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              final state = Provider.of<AppState>(
                                context,
                                listen: false,
                              );
                              final now = DateTime.now();
                              final newEvent =
                                  LifeEvent.create(
                                    title: e.title,
                                    category: e.category,
                                    deviceId: e.deviceId,
                                    eventDateTime: DateTime(
                                      now.year,
                                      now.month,
                                      now.day,
                                      e.eventDateTime.hour,
                                      e.eventDateTime.minute,
                                    ),
                                    description: e.description,
                                    subcategory: e.subcategory,
                                    eventType: e.eventType,
                                    moodScore: e.moodScore,
                                    moodEmoji: e.moodEmoji,
                                    energyLevel: e.energyLevel,
                                    notes: e.notes,
                                    locationName: e.locationName,
                                    tripId: e.tripId,
                                    receiptPath: e.receiptImagePath,
                                  ).copyWith(
                                    tags: List<String>.from(_tags),
                                    isFlagged: false,
                                  );
                              if (fd != null) {
                                newEvent.financialDetail = FinancialDetail(
                                  id: const Uuid().v4(),
                                  eventId: newEvent.id,
                                  amount: fd.amount,
                                  currency: fd.currency,
                                  transactionType: fd.transactionType,
                                  paymentMethod: fd.paymentMethod,
                                  paymentPlatform: fd.paymentPlatform,
                                  accountId: fd.accountId,
                                  toAccountId: fd.toAccountId,
                                  forPersonId: fd.forPersonId,
                                  isReimbursable: fd.isReimbursable,
                                  isReimbursed: false,
                                  reimbursedAmount: 0,
                                  reimbursedBy: null,
                                  linkedEventId: fd.linkedEventId,
                                  isTaxRelevant: fd.isTaxRelevant,
                                  taxCategory: fd.taxCategory,
                                );
                              }
                              await state.addEvent(newEvent);
                              if (mounted) {
                                AppToast.show(
                                  context,
                                  'Duplicated successfully!',
                                  type: 'success',
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AnalysisColors.accentPrimary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Confirm Duplicate'),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: AnalysisColors.textTertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          // Share
          Expanded(
            child: _quickActionBtn(
              icon: Icons.share_rounded,
              label: 'Share',
              color: AnalysisColors.accentTertiary,
              onTap: () {
                final fd = _event.financialDetail;
                final title = _event.title;
                final summary =
                    'Life Ledger Entry\n'
                    '------------------------------\n'
                    '$title\n'
                    'Category: ${_event.category}\n'
                    'Date: ${DateFormat('d MMM yyyy').format(_event.eventDateTime)}\n'
                    '${fd != null ? 'Amount: ${fd.transactionType == TransactionType.debit ? '-' : '+'}${Money.fromRupees(fd.amount).format()}\n' : ''}'
                    '${_event.notes?.isNotEmpty == true ? 'Notes: ${_event.notes}\n' : ''}'
                    '${_tags.isNotEmpty ? 'Tags: ${_tags.map((t) => '#$t').join(' ')}' : ''}';
                Clipboard.setData(ClipboardData(text: summary));
                AppToast.show(context, 'Summary copied!');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------
  // SPLIT & SETTLEMENT PANEL
  // -------------------------------------------------------------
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
              border: Border.all(
                color: AnalysisColors.accentPrimary.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.call_split_rounded,
                  color: AnalysisColors.accentPrimary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Split this Expense',
                        style: TextStyle(
                          color: AnalysisColors.accentPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Divide the cost with friends or colleagues',
                        style: TextStyle(
                          color: AnalysisColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AnalysisColors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Has split data — show full panel
    final totalAmount = fd.amount;
    final assignedAmount = _splitLedger.fold<double>(
      0,
      (sum, r) => sum + ((r['share_amount'] as num?)?.toDouble() ?? 0),
    );
    final yourShare = totalAmount - assignedAmount;
    final hasAnySettled = _splitLedger.any(
      (r) => (r['is_settled'] as int?) == 1,
    );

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
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 18,
                    color: AnalysisColors.accentPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Split & Settlement',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AnalysisColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  // Edit split button
                  GestureDetector(
                    onTap: _openSplitSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AnalysisColors.accentPrimary.withValues(
                          alpha: 0.1,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            size: 12,
                            color: AnalysisColors.accentPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Edit',
                            style: TextStyle(
                              fontSize: 11,
                              color: AnalysisColors.accentPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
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
              Divider(
                height: 1,
                color: AnalysisColors.divider,
                indent: 16,
                endIndent: 16,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AnalysisColors.accentPrimary.withValues(
                          alpha: 0.15,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        size: 16,
                        color: AnalysisColors.accentPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'You (Your Share)',
                            style: TextStyle(
                              color: AnalysisColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Money.fromRupees(yourShare).format(),
                      style: TextStyle(
                        color: AnalysisColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Unsplit footer — only if nothing is settled
            if (!hasAnySettled) ...[
              Divider(height: 1, color: AnalysisColors.divider),
              InkWell(
                onTap: _unsplit,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.undo_rounded,
                        size: 14,
                        color: AnalysisColors.expense,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Undo Split',
                        style: TextStyle(
                          fontSize: 12,
                          color: AnalysisColors.expense,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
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
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSettled
                      ? AnalysisColors.income.withValues(alpha: 0.15)
                      : AnalysisColors.expense.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isSettled ? Icons.check_rounded : Icons.hourglass_top_rounded,
                  size: 16,
                  color: isSettled
                      ? AnalysisColors.income
                      : AnalysisColors.expense,
                ),
              ),
              const SizedBox(width: 10),
              // Name + status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      personName,
                      style: TextStyle(
                        color: AnalysisColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    if (isSettled && settledAt != null)
                      Text(
                        'Settled ${DateFormat('d MMM yyyy').format(settledAt)}',
                        style: TextStyle(
                          color: AnalysisColors.income,
                          fontSize: 11,
                        ),
                      )
                    else
                      Text(
                        'Pending',
                        style: TextStyle(
                          color: AnalysisColors.expense,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              // Amount
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Money.fromRupees(shareAmount).format(),
                    style: TextStyle(
                      color: isSettled
                          ? AnalysisColors.textSecondary
                          : AnalysisColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      decoration: isSettled ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (isSettled)
                    Text(
                      'Paid',
                      style: TextStyle(
                        color: AnalysisColors.income,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 10,
                    color: AnalysisColors.income,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Income recorded',
                    style: TextStyle(
                      fontSize: 10,
                      color: AnalysisColors.income,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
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
                label: Text(
                  'Settle $personName\'s Share',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AnalysisColors.income.withValues(
                    alpha: 0.15,
                  ),
                  foregroundColor: AnalysisColors.income,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),
        Divider(
          height: 1,
          color: AnalysisColors.divider,
          indent: 16,
          endIndent: 16,
        ),
      ],
    );
  }

  // -------------------------------------------------------------
  // HELPERS
  // -------------------------------------------------------------
  Widget _settleOption(
    BuildContext ctx, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required int value,
  }) {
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: AnalysisColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AnalysisColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AnalysisColors.textTertiary,
              size: 20,
            ),
          ],
        ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: TextStyle(fontSize: 13, color: AnalysisColors.textTertiary),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AnalysisColors.textPrimary,
              ),
            ),
          ),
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
