import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/utils/app_state.dart';

class SavingsGoalScreen extends StatelessWidget {
  const SavingsGoalScreen({super.key});

  static List<Color> get _goalColors => [
    AnalysisColors.income, AnalysisColors.accentPrimary, AnalysisColors.accentPurple,
    AnalysisColors.accentTertiary, AnalysisColors.expense, AnalysisColors.catEducation,
  ];

  static const _goalIcons = [
    Icons.home_rounded, Icons.flight_takeoff_rounded, Icons.directions_car_rounded,
    Icons.school_rounded, Icons.devices_rounded, Icons.savings_rounded,
    Icons.favorite_rounded, Icons.beach_access_rounded,
  ];

  static final Map<String, IconData> _iconLookup = {
    for (final ic in _goalIcons) ic.codePoint.toString(): ic,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        backgroundColor: AnalysisColors.layer0,
        title: Text('Savings Goals'),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded),
            onPressed: () => _showGoalDialog(context),
          ),
        ],
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final goals = state.savingsGoals;

          if (goals.isEmpty) {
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
                    child: Icon(Icons.savings_rounded, size: 40, color: AnalysisColors.accentPrimary),
                  ),
                  SizedBox(height: 16),
                  Text('No Goals Yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                  SizedBox(height: 8),
                  Text('Set savings goals and\ntrack your progress', style: TextStyle(color: AnalysisColors.textTertiary, height: 1.5), textAlign: TextAlign.center),
                  SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showGoalDialog(context),
                    icon: Icon(Icons.add_rounded),
                    label: Text('Create Goal'),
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

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: goals.length,
            itemBuilder: (ctx, i) {
              final g = goals[i];
              final id = g['id'] as String;
              final name = g['name'] as String;
              final target = (g['target_amount'] as num).toDouble();
              final current = (g['current_amount'] as num).toDouble();
              final ratio = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
              final pct = (ratio * 100).toStringAsFixed(1);
              final remaining = (target - current).clamp(0.0, double.infinity);
              final colorHex = g['color'] as String?;
              final color = colorHex != null ? Color(int.parse(colorHex)) : _goalColors[i % _goalColors.length];
              final iconKey = g['icon'] as String?;
              final icon = (iconKey != null ? _iconLookup[iconKey] : null) ?? Icons.savings_rounded;
              final targetDateMs = g['target_date'] as int?;
              final isDone = ratio >= 1.0;

              return Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: AnalysisColors.layer2,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDone ? color.withValues(alpha: 0.6) : AnalysisColors.divider,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 16, 8, 12),
                        child: Row(
                          children: [
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(icon, color: color, size: 22),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Text(name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                                    if (isDone) ...[
                                      SizedBox(width: 8),
                                      Container(
                                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                                        child: Text('DONE!', style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w800)),
                                      ),
                                    ],
                                  ]),
                                  if (targetDateMs != null)
                                    Text(
                                      'Target: ${DateFormat('dd MMM yyyy').format(DateTime.fromMillisecondsSinceEpoch(targetDateMs))}',
                                      style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary),
                                    ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              color: AnalysisColors.layer2,
                              onSelected: (v) {
                                if (v == 'add') _showAddMoneyDialog(context, id, current, target);
                                if (v == 'edit') _showGoalDialog(context, existing: g);
                                if (v == 'delete') showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: AnalysisColors.layer1,
                                    title: Text('Delete Goal?', style: TextStyle(color: AnalysisColors.textPrimary)),
                                    content: Text('Delete "$name"? All progress will be lost permanently.',
                                        style: TextStyle(color: AnalysisColors.textSecondary)),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx),
                                          child: Text('Cancel', style: TextStyle(color: AnalysisColors.textTertiary))),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.expense),
                                        onPressed: () {
                                          Provider.of<AppState>(context, listen: false).deleteSavingsGoal(id);
                                          Navigator.pop(ctx);
                                        },
                                        child: Text('Delete', style: TextStyle(color: Colors.white)),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(value: 'add', child: Text('Add Money')),
                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AnalysisColors.expense))),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Progress
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          children: [
                            // Ring + amounts
                            Row(
                              children: [
                                SizedBox(
                                  width: 56, height: 56,
                                  child: Stack(children: [
                                    CircularProgressIndicator(
                                      value: ratio,
                                      backgroundColor: AnalysisColors.divider,
                                      valueColor: AlwaysStoppedAnimation(color),
                                      strokeWidth: 5,
                                      strokeCap: StrokeCap.round,
                                    ),
                                    Center(
                                      child: Text('$pct%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                                    ),
                                  ]),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Text('₹${_fmt(current)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
                                        Text(' / ₹${_fmt(target)}', style: TextStyle(fontSize: 13, color: AnalysisColors.textTertiary)),
                                      ]),
                                      SizedBox(height: 4),
                                      Text(
                                        isDone ? 'ðŸŽ‰ Goal reached!' : '₹${_fmt(remaining)} remaining',
                                        style: TextStyle(fontSize: 12, color: isDone ? color : AnalysisColors.textTertiary),
                                      ),
                                    ],
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () => _showAddMoneyDialog(context, id, current, target),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: color.withValues(alpha: 0.15),
                                    foregroundColor: color,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    textStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                  ),
                                  child: Text('+ Add'),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                backgroundColor: AnalysisColors.divider,
                                valueColor: AlwaysStoppedAnimation(color),
                                minHeight: 8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }

  void _showAddMoneyDialog(BuildContext context, String id, double current, double target) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        alignment: Alignment.topCenter,
        backgroundColor: AnalysisColors.layer2,
        title: Text('Add Money'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(prefixText: '₹ ', hintText: '0'),
          style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
          TextButton(
            onPressed: () {
              final add = double.tryParse(ctrl.text);
              if (add != null && add > 0) {
                final newAmount = (current + add).clamp(0.0, target);
                Provider.of<AppState>(context, listen: false).updateGoalAmount(id, newAmount.toDouble());
                Navigator.pop(ctx);
              }
            },
            child: Text('Add', style: TextStyle(color: AnalysisColors.accentPrimary)),
          ),
        ],
      ),
    );
  }

  void _showGoalDialog(BuildContext context, {Map<String, dynamic>? existing}) {
    final nameCtrl = TextEditingController(text: existing != null ? existing['name'] as String : '');
    final targetCtrl = TextEditingController(text: existing != null ? (existing['target_amount'] as num).toDouble().toStringAsFixed(0) : '');
    Color selectedColor = existing != null ? Color(int.tryParse(existing['color'] as String? ?? '') ?? _goalColors[0].toARGB32()) : _goalColors[0];
    IconData selectedIcon = existing != null
        ? (_iconLookup[existing['icon'] as String? ?? ''] ?? Icons.savings_rounded)
        : Icons.savings_rounded;
    DateTime? targetDate;
    final isEdit = existing != null;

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
                Text(isEdit ? 'Edit Goal' : 'New Savings Goal',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AnalysisColors.textPrimary)),
                SizedBox(height: 20),
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  decoration: InputDecoration(labelText: 'Goal Name', hintText: 'e.g., Emergency Fund, New Car'),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(labelText: 'Target Amount (₹)', prefixText: '₹ '),
                ),
                SizedBox(height: 20),
                Text('Pick a Color', style: TextStyle(fontSize: 12, color: AnalysisColors.textTertiary)),
                SizedBox(height: 8),
                Wrap(spacing: 8, children: _goalColors.map((c) => GestureDetector(
                  onTap: () => setModal(() => selectedColor = c),
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: selectedColor == c ? Border.all(color: AnalysisColors.textPrimary, width: 3) : null,
                    ),
                  ),
                )).toList()),
                SizedBox(height: 16),
                Text('Pick an Icon', style: TextStyle(fontSize: 12, color: AnalysisColors.textTertiary)),
                SizedBox(height: 8),
                Wrap(spacing: 8, children: _goalIcons.map((ic) => GestureDetector(
                  onTap: () => setModal(() => selectedIcon = ic),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: selectedIcon == ic ? selectedColor.withValues(alpha: 0.2) : AnalysisColors.layer2,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: selectedIcon == ic ? selectedColor : AnalysisColors.divider),
                    ),
                    child: Icon(ic, size: 20, color: selectedIcon == ic ? selectedColor : AnalysisColors.textTertiary),
                  ),
                )).toList()),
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
                      final name = nameCtrl.text.trim();
                      final target = double.tryParse(targetCtrl.text);
                      String err = '';
                      if (name.isEmpty) err = 'Goal name is required.';
                      else if (target == null || target <= 0) err = 'Enter a target amount greater than 0.';
                      if (err.isNotEmpty) { setModal(() => _errorMsg = err); return; }
                      await Provider.of<AppState>(ctx, listen: false).saveSavingsGoal(
                        id: existing?['id'] as String?,
                        name: name,
                        targetAmount: target!,
                        currentAmount: existing != null ? (existing['current_amount'] as num).toDouble() : 0,
                        color: selectedColor.toARGB32().toString(),
                        icon: selectedIcon.codePoint.toString(),
                        targetDate: targetDate,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(isEdit ? 'Save Changes' : 'Create Goal',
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
}
