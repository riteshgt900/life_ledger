import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/entities.dart';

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
        backgroundColor: AppTheme.cardDark,
        title: const Text('Add Person', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name', labelStyle: TextStyle(color: AppTheme.textSecondary)),
              style: const TextStyle(color: Colors.white),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone (Optional)', labelStyle: TextStyle(color: AppTheme.textSecondary)),
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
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
            child: const Text('Add', style: TextStyle(color: AppTheme.accentPurple, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _settleDebt(String personId, String name, double amount) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: Text('Settle with $name?', style: const TextStyle(color: Colors.white)),
        content: Text(
          'Mark ${NumberFormat.simpleCurrency(name: 'INR').format(amount)} as paid?',
          style: const TextStyle(color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Settle', style: TextStyle(color: AppTheme.accentGreen, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await Provider.of<AppState>(context, listen: false).settleDebt(personId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Settled with $name'), backgroundColor: AppTheme.accentGreen),
      );
      setState(() {}); // Refresh list
    }
  }

  Future<void> _deleteData(String personId, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: Text('Delete $name?', style: const TextStyle(color: Colors.white)),
        content: const Text(
          'This will permanently remove this person and hide their debts. This cannot be undone.',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppTheme.accentRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await Provider.of<AppState>(context, listen: false).deletePerson(personId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted $name'), backgroundColor: AppTheme.accentRed),
      );
      setState(() {}); 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        title: const Text('Debt Manager', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(onPressed: _showAddPersonDialog, icon: const Icon(Icons.person_add_rounded)),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: Provider.of<AppState>(context).getDebts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.accentPurple));
          }

          final debts = snapshot.data ?? [];

          if (debts.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.thumb_up_alt_rounded, size: 60, color: AppTheme.textMuted),
                  SizedBox(height: 16),
                  Text('No outstanding debts!', style: TextStyle(color: AppTheme.textMuted, fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: debts.length,
            itemBuilder: (context, index) {
              final debt = debts[index];
              final amount = (debt['total_owed'] as num).toDouble();
              return Card(
                color: AppTheme.cardDark,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.accentPurple.withValues(alpha: 0.2),
                    child: Text(
                      (debt['person_name'] as String)[0].toUpperCase(),
                      style: const TextStyle(color: AppTheme.accentPurple, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(debt['person_name'] as String, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  subtitle: Text('${debt['transaction_count']} transactions', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        NumberFormat.simpleCurrency(name: 'INR').format(amount),
                        style: const TextStyle(color: AppTheme.accentRed, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.check_circle_outline_rounded, color: AppTheme.accentGreen),
                        onPressed: () => _settleDebt(debt['person_id'], debt['person_name'], amount),
                        tooltip: 'Settle Up',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.textMuted),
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
