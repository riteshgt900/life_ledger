import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';

class SavingsGoalScreen extends StatelessWidget {
  const SavingsGoalScreen({super.key});

  static const _goalColors = [
    Color(0xFF4CAF50), Color(0xFF2196F3), Color(0xFF9C27B0),
    Color(0xFFFF9800), Color(0xFFF44336), Color(0xFF00BCD4),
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
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        title: const Text('Savings Goals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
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
                      color: AppTheme.accentBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(Icons.savings_rounded, size: 40, color: AppTheme.accentBlue),
                  ),
                  const SizedBox(height: 16),
                  const Text('No Goals Yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  const Text('Set savings goals and\ntrack your progress', style: TextStyle(color: AppTheme.textMuted, height: 1.5), textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showGoalDialog(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create Goal'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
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
                padding: const EdgeInsets.only(bottom: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDone ? color.withValues(alpha: 0.6) : AppTheme.dividerColor,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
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
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                                    if (isDone) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                                        child: Text('DONE!', style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w800)),
                                      ),
                                    ],
                                  ]),
                                  if (targetDateMs != null)
                                    Text(
                                      'Target: ${DateFormat('dd MMM yyyy').format(DateTime.fromMillisecondsSinceEpoch(targetDateMs))}',
                                      style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                    ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              color: AppTheme.cardDark,
                              onSelected: (v) {
                                if (v == 'add') _showAddMoneyDialog(context, id, current, target);
                                if (v == 'edit') _showGoalDialog(context, existing: g);
                                if (v == 'delete') Provider.of<AppState>(context, listen: false).deleteSavingsGoal(id);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'add', child: Text('Add Money')),
                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppTheme.accentRed))),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Progress
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                                      backgroundColor: AppTheme.dividerColor,
                                      valueColor: AlwaysStoppedAnimation(color),
                                      strokeWidth: 5,
                                      strokeCap: StrokeCap.round,
                                    ),
                                    Center(
                                      child: Text('$pct%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                                    ),
                                  ]),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        Text('₹${_fmt(current)}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
                                        Text(' / ₹${_fmt(target)}', style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                                      ]),
                                      const SizedBox(height: 4),
                                      Text(
                                        isDone ? '🎉 Goal reached!' : '₹${_fmt(remaining)} remaining',
                                        style: TextStyle(fontSize: 12, color: isDone ? color : AppTheme.textMuted),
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
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                  ),
                                  child: const Text('+ Add'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                backgroundColor: AppTheme.dividerColor,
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
        backgroundColor: AppTheme.cardDark,
        title: const Text('Add Money'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(prefixText: '₹ ', hintText: '0'),
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final add = double.tryParse(ctrl.text);
              if (add != null && add > 0) {
                final newAmount = (current + add).clamp(0.0, target);
                Provider.of<AppState>(context, listen: false).updateGoalAmount(id, newAmount.toDouble());
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add', style: TextStyle(color: AppTheme.accentBlue)),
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
      backgroundColor: AppTheme.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isEdit ? 'Edit Goal' : 'New Savings Goal',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                const SizedBox(height: 20),
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(labelText: 'Goal Name', hintText: 'e.g., Emergency Fund, New Car'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.w700),
                  decoration: const InputDecoration(labelText: 'Target Amount (₹)', prefixText: '₹ '),
                ),
                const SizedBox(height: 20),
                const Text('Pick a Color', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: _goalColors.map((c) => GestureDetector(
                  onTap: () => setModal(() => selectedColor = c),
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: selectedColor == c ? Border.all(color: Colors.white, width: 3) : null,
                    ),
                  ),
                )).toList()),
                const SizedBox(height: 16),
                const Text('Pick an Icon', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: _goalIcons.map((ic) => GestureDetector(
                  onTap: () => setModal(() => selectedIcon = ic),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: selectedIcon == ic ? selectedColor.withValues(alpha: 0.2) : AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: selectedIcon == ic ? selectedColor : AppTheme.dividerColor),
                    ),
                    child: Icon(ic, size: 20, color: selectedIcon == ic ? selectedColor : AppTheme.textMuted),
                  ),
                )).toList()),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      final name = nameCtrl.text.trim();
                      final target = double.tryParse(targetCtrl.text);
                      if (name.isEmpty || target == null || target <= 0) return;
                      await Provider.of<AppState>(ctx, listen: false).saveSavingsGoal(
                        id: existing?['id'] as String?,
                        name: name,
                        targetAmount: target,
                        currentAmount: existing != null ? (existing['current_amount'] as num).toDouble() : 0,
                        color: selectedColor.toARGB32().toString(),
                        icon: selectedIcon.codePoint.toString(),
                        targetDate: targetDate,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(isEdit ? 'Save Changes' : 'Create Goal',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
