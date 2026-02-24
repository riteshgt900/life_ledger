import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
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
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        alignment: Alignment.topCenter,
        backgroundColor: AnalysisColors.layer2,
        title: Text('Add Person', style: TextStyle(color: AnalysisColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Name', labelStyle: TextStyle(color: AnalysisColors.textSecondary)),
              style: TextStyle(color: AnalysisColors.textPrimary),
            ),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(labelText: 'Phone (Optional)', labelStyle: TextStyle(color: AnalysisColors.textSecondary)),
              style: TextStyle(color: AnalysisColors.textPrimary),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                Provider.of<AppState>(context, listen: false).addPerson(
                  nameController.text.trim(),
                  phone: phoneController.text.trim(),
                );
                Navigator.pop(ctx);
              }
            },
            child: Text('Add', style: TextStyle(color: AnalysisColors.accentPurple, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _settleDebt(String personId, String name, double amount) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        alignment: Alignment.topCenter,
        backgroundColor: AnalysisColors.layer2,
        title: Text('Settle with $name?', style: TextStyle(color: AnalysisColors.textPrimary)),
        content: Text(
          'Mark ${NumberFormat.simpleCurrency(name: 'INR').format(amount)} as paid?',
          style: TextStyle(color: AnalysisColors.textPrimary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Settle', style: TextStyle(color: AnalysisColors.income, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await Provider.of<AppState>(context, listen: false).settleDebt(personId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Settled with $name'), backgroundColor: AnalysisColors.income),
      );
      setState(() {}); // Refresh list
    }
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted $name'), backgroundColor: AnalysisColors.expense),
      );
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
                        icon: Icon(Icons.check_circle_outline_rounded, color: AnalysisColors.income),
                        onPressed: () => _settleDebt(debt['person_id'], debt['person_name'], amount),
                        tooltip: 'Settle Up',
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
