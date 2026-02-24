import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../infrastructure/database/app_database.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/theme/color_tokens.dart';
import '../../../../core/theme/text_tokens.dart';
import '../../../../core/components/glass_card.dart';

class UpcomingPaymentsScreen extends StatefulWidget {
  @override
  _UpcomingPaymentsScreenState createState() => _UpcomingPaymentsScreenState();
}

class _UpcomingPaymentsScreenState extends State<UpcomingPaymentsScreen> {
  final AppDatabase _db = AppDatabase();
  List<RecurringTransaction> _upcoming = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUpcoming();
  }

  Future<void> _loadUpcoming() async {
    final active = await _db.getActiveRecurringTransactions();
    final now = DateTime.now();
    final cutoff = now.add(const Duration(days: 30));
    
    // Generate all occurrences within the next 30 days
    List<RecurringTransaction> occurrences = [];
    
    for (var tx in active) {
      DateTime simulatedDate = tx.nextDueDate;
      while (simulatedDate.isBefore(cutoff)) {
        if (simulatedDate.isAfter(now) || isSameDay(simulatedDate, now)) {
          occurrences.add(
            RecurringTransaction(
              id: '${tx.id}_${simulatedDate.millisecondsSinceEpoch}',
              title: tx.title,
              amount: tx.amount,
              category: tx.category,
              frequency: tx.frequency,
              nextDueDate: simulatedDate, // store the specific occurrence date
              isActive: tx.isActive,
            )
          );
        }
        
        // Advance simulated date
        switch (tx.frequency) {
          case Frequency.daily: simulatedDate = simulatedDate.add(const Duration(days: 1)); break;
          case Frequency.weekly: simulatedDate = simulatedDate.add(const Duration(days: 7)); break;
          case Frequency.monthly: simulatedDate = DateTime(simulatedDate.year, simulatedDate.month + 1, simulatedDate.day); break;
          case Frequency.yearly: simulatedDate = DateTime(simulatedDate.year + 1, simulatedDate.month, simulatedDate.day); break;
          case Frequency.custom: simulatedDate = DateTime(simulatedDate.year, simulatedDate.month + 1, simulatedDate.day); break;
        }
      }
    }
    
    occurrences.sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    
    setState(() {
      _upcoming = occurrences;
      _isLoading = false;
    });
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('30-Day Outlook', style: TextStyle(color: AnalysisColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AnalysisColors.textPrimary),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary))
          : _upcoming.isEmpty
              ? Center(child: Text('No upcoming payments in 30 days.', style: TextStyle(color: AnalysisColors.textSecondary)))
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: _upcoming.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final tx = _upcoming[index];
                    final daysLeft = tx.nextDueDate.difference(DateTime.now()).inDays;
                    final format = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
                    final dateFormat = DateFormat('MMM dd');
                    
                    String dueLabel = daysLeft == 0 ? 'Due Today'
                                    : daysLeft == 1 ? 'Due Tomorrow'
                                    : 'In $daysLeft days';
                                    
                    Color dueColor = daysLeft <= 3 ? AnalysisColors.expense : AnalysisColors.textSecondary;

                    return GlassCard(
                      borderRadius: 12,
                      gradient: LinearGradient(
                        colors: [AnalysisColors.layer1, AnalysisColors.layer2],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AnalysisColors.layer2,
                          child: Text(dateFormat.format(tx.nextDueDate).split(' ')[1], style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold)),
                        ),
                        title: Text(tx.title, style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w600)),
                        subtitle: Text(dueLabel, style: TextStyle(color: dueColor, fontSize: 12)),
                        trailing: Text(format.format(tx.amount), style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    );
                  },
                ),
    );
  }
}
