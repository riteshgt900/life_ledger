import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/constants/category_constants.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        title: Text('Budget Manager'),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded),
            tooltip: 'Add Budget',
            onPressed: () => _showBudgetDialog(context),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final budgets = state.budgets;
          final spentMap = state.monthlySpentByCategory;
          final now = DateTime.now();

          if (budgets.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.accentGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(Icons.account_balance_wallet_rounded, size: 40, color: AppTheme.accentGreen),
                  ),
                  SizedBox(height: 16),
                  Text('No Budgets Yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  SizedBox(height: 8),
                  Text('Set monthly limits per category\nto track your spending', style: TextStyle(color: AppTheme.textMuted, height: 1.5), textAlign: TextAlign.center),
                  SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showBudgetDialog(context),
                    icon: Icon(Icons.add_rounded),
                    label: Text('Add Budget'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    ),
                  ),
                ],
              ),
            );
          }

          // Overall summary
          double totalBudget = budgets.fold(0, (s, b) => s + (b['amount'] as num).toDouble());
          double totalSpent = 0;
          for (final b in budgets) {
            final cat = b['category'] as String;
            totalSpent += _spentForCategory(spentMap, cat);
          }

          return CustomScrollView(
            slivers: [
              // Summary card
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppTheme.cardGradient,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('MMMM yyyy').format(now),
                          style: TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 12),
                        Row(
                          children: [
                            _summaryChip('Budget', '₹${_fmt(totalBudget)}', AppTheme.accentBlue),
                            SizedBox(width: 12),
                            _summaryChip('Spent', '₹${_fmt(totalSpent)}', AppTheme.accentRed),
                            SizedBox(width: 12),
                            _summaryChip('Left', '₹${_fmt((totalBudget - totalSpent).clamp(0, double.infinity))}', AppTheme.accentGreen),
                          ],
                        ),
                        SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: totalBudget > 0 ? (totalSpent / totalBudget).clamp(0, 1) : 0,
                            backgroundColor: AppTheme.dividerColor,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              totalSpent / totalBudget > 0.9 ? AppTheme.accentRed : AppTheme.accentGreen,
                            ),
                            minHeight: 8,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '${(totalBudget > 0 ? (totalSpent / totalBudget * 100).clamp(0, 999) : 0).toStringAsFixed(1)}% of total budget used',
                          style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Budget list
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final b = budgets[i];
                      final id = b['id'] as String;
                      final category = b['category'] as String;
                      final limit = (b['amount'] as num).toDouble();
                      final spent = _spentForCategory(spentMap, category);
                      final ratio = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
                      final isOver = spent > limit;
                      final color = isOver ? AppTheme.accentRed : (ratio > 0.8 ? AppTheme.accentOrange : AppTheme.accentGreen);
                      final categoryIcon = _findCategoryIcon(category);
                      final categoryColor = _findCategoryColor(category);

                      return Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isOver ? AppTheme.accentRed.withValues(alpha: 0.4) : AppTheme.dividerColor,
                            ),
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: EdgeInsets.fromLTRB(16, 14, 8, 10),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38, height: 38,
                                      decoration: BoxDecoration(
                                        color: categoryColor.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(categoryIcon, size: 18, color: categoryColor),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            category.split(' > ').last,
                                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                                          ),
                                          if (category.contains(' > '))
                                            Text(
                                              category.split(' > ').first,
                                              style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (isOver)
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppTheme.accentRed.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text('OVER!', style: TextStyle(fontSize: 10, color: AppTheme.accentRed, fontWeight: FontWeight.w700)),
                                      ),
                                    PopupMenuButton<String>(
                                      color: AppTheme.cardDark,
                                      onSelected: (v) {
                                        if (v == 'edit') _showBudgetDialog(context, existingId: id, existingCategory: category, existingAmount: limit);
                                        if (v == 'delete') state.deleteBudget(id);
                                      },
                                      itemBuilder: (_) => [
                                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                                        PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppTheme.accentRed))),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        backgroundColor: AppTheme.dividerColor,
                                        valueColor: AlwaysStoppedAnimation<Color>(color),
                                        minHeight: 6,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Text(
                                          '₹${_fmt(spent)} spent',
                                          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600),
                                        ),
                                        Spacer(),
                                        Text(
                                          'of ₹${_fmt(limit)}',
                                          style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: budgets.length,
                  ),
                ),
              ),
              SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          );
        },
      ),
    );
  }

  double _spentForCategory(Map<String, double> spentMap, String category) {
    double total = 0;
    for (final entry in spentMap.entries) {
      if (entry.key == category || entry.key.startsWith('$category > ') || category.startsWith('${entry.key} >')) {
        total += entry.value;
      }
    }
    return total;
  }

  String _fmt(double value) {
    if (value >= 100000) return '${(value / 100000).toStringAsFixed(1)}L';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }

  Widget _summaryChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w500)),
            SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
            ),
          ],
        ),
      ),
    );
  }

  void _showBudgetDialog(BuildContext context, {String? existingId, String? existingCategory, double? existingAmount}) {
    final amountCtrl = TextEditingController(text: existingAmount?.toStringAsFixed(0) ?? '');
    String selectedCategory = existingCategory ?? 'Food';
    final state = Provider.of<AppState>(context, listen: false);
    final isEditing = existingId != null;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceDark,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Edit Budget' : 'New Budget',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                SizedBox(height: 20),
                // Category dropdown
                Text('Category', style: TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w500)),
                SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.dividerColor),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedCategory,
                      isExpanded: true,
                      dropdownColor: AppTheme.cardDark,
                      style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                      items: CategoryConstants.rootCategories.map((c) => DropdownMenuItem(
                        value: c.name,
                        child: Text(c.name),
                      )).toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => selectedCategory = v);
                      },
                    ),
                  ),
                ),
                SizedBox(height: 16),
                // Amount
                Text('Monthly Limit (₹)', style: TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w500)),
                SizedBox(height: 8),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  autofocus: !isEditing,
                  style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    hintText: '0',
                  ),
                ),
                SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      final amount = double.tryParse(amountCtrl.text);
                      if (amount == null || amount <= 0) return;
                      await state.saveBudget(
                        id: existingId,
                        category: selectedCategory,
                        amount: amount,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(isEditing ? 'Save Changes' : 'Set Budget', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
    amountCtrl.dispose;
  }

  IconData _findCategoryIcon(String path) {
    for (final cat in CategoryConstants.defaultCategories.reversed) {
      if (path.contains(cat.name)) return cat.icon;
    }
    return Icons.category_rounded;
  }

  Color _findCategoryColor(String path) {
    for (final cat in CategoryConstants.defaultCategories.reversed) {
      if (path.contains(cat.name)) return cat.color;
    }
    return AppTheme.accentBlue;
  }
}
