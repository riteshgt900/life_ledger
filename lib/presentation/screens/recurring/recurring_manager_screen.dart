import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../infrastructure/database/app_database.dart';
import '../../../../core/theme/color_tokens.dart';
import '../../../../core/theme/text_tokens.dart';
import '../../../../core/components/glass_card.dart';
import 'add_recurring_screen.dart';
import 'upcoming_payments_screen.dart';

class RecurringManagerScreen extends StatefulWidget {
  @override
  _RecurringManagerScreenState createState() => _RecurringManagerScreenState();
}

class _RecurringManagerScreenState extends State<RecurringManagerScreen> {
  final AppDatabase _db = AppDatabase();
  List<RecurringTransaction> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final data = await _db.getActiveRecurringTransactions();
    setState(() {
      _transactions = data;
      _isLoading = false;
    });
  }

  Future<void> _deleteTransaction(String id) async {
    await _db.deleteRecurringTransaction(id);
    _loadTransactions();
  }

  Future<void> _toggleTransactionActive(RecurringTransaction tx) async {
    final updated = RecurringTransaction(
      id: tx.id,
      title: tx.title,
      amount: tx.amount,
      category: tx.category,
      frequency: tx.frequency,
      nextDueDate: tx.nextDueDate,
      isActive: !tx.isActive,
    );
    await _db.updateRecurringTransaction(updated);
    _loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Recurring Expenses', style: TextStyle(color: AnalysisColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AnalysisColors.textPrimary),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_month_rounded, color: AnalysisColors.accentPrimary),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => UpcomingPaymentsScreen()));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => AddRecurringScreen()));
          _loadTransactions();
        },
        backgroundColor: AnalysisColors.accentPrimary,
        child: Icon(Icons.add, color: AnalysisColors.layer0),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary))
          : Column(
              children: [
                _buildHeader(),
                Expanded(child: _buildList()),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GlassCard(
        borderRadius: 24,
        gradient: LinearGradient(
          colors: [AnalysisColors.expense, AnalysisColors.expenseDim],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text('Active Rules', style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 16)),
              const SizedBox(height: 8),
              Text(
                '${_transactions.where((t) => t.isActive).length}',
                style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 36, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Auto-posting recurring expenses',
                style: TextStyle(color: AnalysisColors.textPrimary.withOpacity(0.7), fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_transactions.isEmpty) {
      return Center(
        child: Text('No recurring transactions set up yet.', style: TextStyle(color: AnalysisColors.textSecondary)),
      );
    }

    final format = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
    final dateFormat = DateFormat('MMM dd, yyyy');

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: _transactions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final tx = _transactions[index];
        return Dismissible(
          key: Key(tx.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AnalysisColors.expense,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.delete, color: AnalysisColors.textPrimary),
          ),
          onDismissed: (_) => _deleteTransaction(tx.id),
          child: GlassCard(
            borderRadius: 12,
            gradient: LinearGradient(
              colors: [AnalysisColors.layer2, AnalysisColors.layer3],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AnalysisColors.layer1,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.repeat_rounded, color: AnalysisColors.accentTertiary),
              ),
              title: Text(tx.title, style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text('Next: ${dateFormat.format(tx.nextDueDate)}', 
                      style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 12)),
                  Text(tx.frequency.name.toUpperCase(), 
                      style: TextStyle(color: AnalysisColors.accentPrimary, fontSize: 12)),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(format.format(tx.amount), style: TextStyle(color: tx.isActive ? AnalysisColors.textPrimary : AnalysisColors.textTertiary, fontSize: 16, fontWeight: FontWeight.bold)),
                  Switch(
                    value: tx.isActive,
                    onChanged: (val) => _toggleTransactionActive(tx),
                    activeColor: AnalysisColors.accentPrimary,
                    inactiveThumbColor: AnalysisColors.textTertiary,
                    inactiveTrackColor: AnalysisColors.layer1,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
