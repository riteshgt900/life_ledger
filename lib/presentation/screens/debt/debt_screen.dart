import 'package:flutter/material.dart';
import '../../widgets/person_input_dialog.dart';
import 'package:life_ledger/core/utils/app_toast.dart';
import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';

class DebtScreen extends StatefulWidget {
  const DebtScreen({super.key});

  @override
  State<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends State<DebtScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppState>(context, listen: false).loadPersons();
    });
  }

  void _showAddPersonDialog() {
    showDialog(
      context: context,
      builder: (ctx) => PersonInputDialog(
        onAdd: (name, phone) {
          Provider.of<AppState>(context, listen: false).addPerson(name, phone: phone);
        },
      ),
    );
  }

  Future<void> _settleDebt(String personId, String name, double amount) async {
    if (amount <= 0) return;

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
          bottom: MediaQuery.of(context).viewPadding.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Settle with $name', style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              'Total owed: ${NumberFormat.simpleCurrency(name: 'INR').format(amount)}',
              style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text('How would you like to record this?', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 24),
            _buildOption(
              ctx,
              icon: Icons.auto_awesome_rounded,
              title: 'Settle & Record Payment Received',
              subtitle: 'Marks all debts paid and adds ${NumberFormat.simpleCurrency(name: 'INR').format(amount)} as Income.',
              color: AnalysisColors.income,
              value: 1,
            ),
            const SizedBox(height: 12),
            _buildOption(
              ctx,
              icon: Icons.check_circle_outline_rounded,
              title: 'Mark as Settled Only',
              subtitle: 'Marks debts paid and reduces your net expense accordingly.',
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
      await Provider.of<AppState>(context, listen: false).settleDebt(personId, recordIncome: recordIncome);
      AppToast.show(context, 'Settled with $name', type: 'success');
      setState(() {});
    }
  }

  Widget _buildOption(BuildContext ctx, {required IconData icon, required String title, required String subtitle, required Color color, required int value}) {
    return InkWell(
      onTap: () => Navigator.pop(ctx, value),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 11)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary, size: 18),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteData(String personId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        alignment: Alignment.topCenter,
        backgroundColor: AnalysisColors.layer2,
        title: Text('Delete $name?', style: TextStyle(color: AnalysisColors.textPrimary)),
        content: Text(
          'This will permanently remove this person and hide their debts. This cannot be undone.',
          style: TextStyle(color: AnalysisColors.textPrimary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: TextStyle(color: AnalysisColors.expense, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await Provider.of<AppState>(context, listen: false).deletePerson(personId);
      AppToast.show(context, 'Deleted $name', type: 'error');
      setState(() {}); 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        backgroundColor: AnalysisColors.layer0,
        title: Text('Debt Manager', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(onPressed: _showAddPersonDialog, icon: Icon(Icons.person_add_rounded)),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: Provider.of<AppState>(context).getDebts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: AnalysisColors.accentPurple));
          }

          final debts = snapshot.data ?? [];

          if (debts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.thumb_up_alt_rounded, size: 60, color: AnalysisColors.textTertiary),
                  SizedBox(height: 16),
                  Text('No outstanding debts!', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: debts.length,
            itemBuilder: (context, index) {
              final debt = debts[index];
              final amount = (debt['total_owed'] as num).toDouble();
              return Card(
                color: AnalysisColors.layer2,
                margin: EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: AnalysisColors.accentPurple.withValues(alpha: 0.2),
                    child: Text(
                      (debt['person_name'] as String)[0].toUpperCase(),
                      style: TextStyle(color: AnalysisColors.accentPurple, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(debt['person_name'] as String, style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w600)),
                  subtitle: Text('${debt['transaction_count']} transactions', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        NumberFormat.simpleCurrency(name: 'INR').format(amount),
                        style: TextStyle(color: AnalysisColors.expense, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      SizedBox(width: 8),
                      IconButton(
                        icon: Icon(
                          Icons.check_circle_outline_rounded, 
                          color: amount > 0 ? AnalysisColors.income : AnalysisColors.textTertiary
                        ),
                        onPressed: amount > 0 ? () => _settleDebt(debt['person_id'], debt['person_name'], amount) : null,
                        tooltip: amount > 0 ? 'Settle Up' : 'No pending debt',
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.textTertiary),
                        onPressed: () => _deleteData(debt['person_id'], debt['person_name']),
                        tooltip: 'Delete Person',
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
}
