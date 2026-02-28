import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import '../enums/app_enums.dart';
import '../../infrastructure/database/app_database.dart';
import 'notification_service.dart';

/// Processes all recurring transactions on every app startup.
/// Auto-posts salary (income), loan payments (expense), subscriptions (expense),
/// or any recurring rule the user sets — into the main life event ledger.
class RecurringEngineService {
  final AppDatabase _db;
  final NotificationService _notificationService;

  RecurringEngineService(this._db, this._notificationService);

  /// Run on app startup. Posts every due/overdue recurring transaction to the
  /// ledger and advances the next_due_date. Also fires an "upcoming" notification
  /// for entries due within the next 3 days.
  Future<void> processPendingTransactions({required String deviceId}) async {
    try {
      final activeRecurrings = await _db.getActiveRecurringTransactions();
      final now = DateTime.now();

      for (final tx in activeRecurrings) {
        if (tx.nextDueDate.isBefore(now) || isSameDay(tx.nextDueDate, now)) {
          // Due today or overdue — post it now
          await _postTransaction(tx, deviceId);

          // Advance the due date by one period
          final nextDate = _advanceDate(tx.nextDueDate, tx.frequency);
          final updatedTx = RecurringTransaction(
            id: tx.id,
            title: tx.title,
            amount: tx.amount,
            category: tx.category,
            frequency: tx.frequency,
            nextDueDate: nextDate,
            isActive: tx.isActive,
            isIncome: tx.isIncome,
          );
          await _db.updateRecurringTransaction(updatedTx);

          final typeLabel = tx.isIncome ? 'Income' : 'Expense';
          await _notificationService.showNotification(
            id: tx.id.hashCode,
            title: '✅ Auto-Posted: ${tx.title}',
            body: '$typeLabel of ₹${tx.amount.toStringAsFixed(0)} recorded for today.',
          );
        } else if (tx.nextDueDate.difference(now).inDays <= 3) {
          // Due soon — send upcoming reminder
          final daysLeft = tx.nextDueDate.difference(now).inDays;
          final dayStr = daysLeft == 0 ? 'today' : 'in $daysLeft day${daysLeft > 1 ? 's' : ''}';
          await _notificationService.showNotification(
            id: tx.id.hashCode ^ 0xFF,
            title: '🔔 Upcoming: ${tx.title}',
            body: '₹${tx.amount.toStringAsFixed(0)} is due $dayStr',
          );
        }
      }
    } catch (e) {
      debugPrint('Error processing recurring transactions: $e');
    }
  }

  /// Posts a recurring transaction as a real LifeEvent + FinancialDetail entry.
  Future<void> _postTransaction(RecurringTransaction tx, String deviceId) async {
    // Use isIncome flag to determine event type and transaction type
    final eventType = tx.isIncome ? EventType.income : EventType.expense;
    final txType = tx.isIncome ? TransactionType.credit : TransactionType.debit;

    // Infer from category name if isIncome flag was not set (legacy records)
    final categoryLower = tx.category.toLowerCase();
    final isIncomeByCategory = categoryLower == 'income' || categoryLower == 'salary';
    final resolvedEventType = tx.isIncome || isIncomeByCategory ? EventType.income : eventType;
    final resolvedTxType = tx.isIncome || isIncomeByCategory ? TransactionType.credit : txType;

    final lifeEvent = LifeEvent(
      id: '${tx.id}_${tx.nextDueDate.millisecondsSinceEpoch}',
      eventDateTime: tx.nextDueDate,
      title: tx.title,
      description: 'Auto-generated from Recurring Rule',
      category: tx.category,
      eventType: resolvedEventType,
      isRecurring: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      deviceId: deviceId,
    );

    final finDetail = FinancialDetail(
      id: '${tx.id}_fin_${tx.nextDueDate.millisecondsSinceEpoch}',
      eventId: lifeEvent.id,
      amount: tx.amount,
      transactionType: resolvedTxType,
      isReimbursable: false,
    );

    await _db.insertEvent(lifeEvent, financial: finDetail);
  }

  DateTime _advanceDate(DateTime current, Frequency frequency) {
    switch (frequency) {
      case Frequency.daily:
        return current.add(const Duration(days: 1));
      case Frequency.weekly:
        return current.add(const Duration(days: 7));
      case Frequency.monthly:
        return DateTime(current.year, current.month + 1, current.day,
            current.hour, current.minute);
      case Frequency.yearly:
        return DateTime(current.year + 1, current.month, current.day,
            current.hour, current.minute);
      case Frequency.custom:
        return DateTime(current.year, current.month + 1, current.day,
            current.hour, current.minute);
    }
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
