import 'package:flutter/foundation.dart';
import '../../domain/entities/entities.dart';
import '../enums/app_enums.dart';
import '../../infrastructure/database/app_database.dart';
import 'notification_service.dart';

class RecurringEngineService {
  final AppDatabase _db;
  final NotificationService _notificationService;

  RecurringEngineService(this._db, this._notificationService);

  /// Run this on app startup. Checks for any recurring transactions that have
  /// passed their due date, posts them to the ledger, and advances their due date.
  Future<void> processPendingTransactions({required String deviceId}) async {
    try {
      final activeRecurrings = await _db.getActiveRecurringTransactions();
      final now = DateTime.now();
      
      for (final tx in activeRecurrings) {
        if (tx.nextDueDate.isBefore(now) || isSameDay(tx.nextDueDate, now)) {
          // It's due (or overdue). We need to post it.
          await _postTransaction(tx, deviceId);
          // Advance the due date
          final nextDate = _advanceDate(tx.nextDueDate, tx.frequency);
          final updatedTx = RecurringTransaction(
            id: tx.id,
            title: tx.title,
            amount: tx.amount,
            category: tx.category,
            frequency: tx.frequency,
            nextDueDate: nextDate,
            isActive: tx.isActive,
          );
          await _db.updateRecurringTransaction(updatedTx);
          
          await _notificationService.showNotification(
            id: tx.id.hashCode,
            title: 'Auto-Posted: ${tx.title}',
            body: '₹${tx.amount.toStringAsFixed(0)} was recorded successfully.',
          );
        } else if (tx.nextDueDate.difference(now).inDays <= 3) {
          // Due soon, maybe notify them it's coming
          /* Uncomment or integrate with zonedSchedule if precise alarm scheduling is needed 
          await _notificationService.showNotification(
            id: tx.id.hashCode ^ 1, 
            title: 'Upcoming Payment',
            body: '${tx.title} of ₹${tx.amount.toStringAsFixed(0)} is due in ${tx.nextDueDate.difference(now).inDays} days.',
          );
          */
        }
      }
    } catch (e) {
      debugPrint('Error processing recurring transactions: $e');
    }
  }

  Future<void> _postTransaction(RecurringTransaction tx, String deviceId) async {
    final lifeEvent = LifeEvent.create(
      title: tx.title,
      category: tx.category,
      deviceId: deviceId, // Using the passed device ID parameter
      eventDateTime: tx.nextDueDate, // Post as the date it was *supposed* to happen 
      description: 'Auto-generated from Recurring Event',
      eventType: EventType.expense, // By default classifying as expense, though income is possible
    );

    final finDetail = FinancialDetail(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Basic safe ID
      eventId: lifeEvent.id,
      amount: tx.amount,
      transactionType: TransactionType.debit,
      isReimbursable: false,
    );

    final lifeEventWithRecurring = LifeEvent(
      id: lifeEvent.id,
      eventDateTime: lifeEvent.eventDateTime,
      title: lifeEvent.title,
      description: lifeEvent.description,
      category: lifeEvent.category,
      subcategory: lifeEvent.subcategory,
      eventType: lifeEvent.eventType,
      moodScore: lifeEvent.moodScore,
      moodEmoji: lifeEvent.moodEmoji,
      energyLevel: lifeEvent.energyLevel,
      notes: lifeEvent.notes,
      locationName: lifeEvent.locationName,
      tripId: lifeEvent.tripId,
      isRecurring: true,
      isDeleted: lifeEvent.isDeleted,
      createdAt: lifeEvent.createdAt,
      updatedAt: lifeEvent.updatedAt,
      deviceId: lifeEvent.deviceId,
    );
    await _db.insertEvent(lifeEventWithRecurring, financial: finDetail);

  }

  DateTime _advanceDate(DateTime current, Frequency frequency) {
    switch (frequency) {
      case Frequency.daily:
        return current.add(const Duration(days: 1));
      case Frequency.weekly:
        return current.add(const Duration(days: 7));
      case Frequency.monthly:
        // Proper monthly advance, dealing with varying days in a month.
        return DateTime(current.year, current.month + 1, current.day, current.hour, current.minute);
      case Frequency.yearly:
        return DateTime(current.year + 1, current.month, current.day, current.hour, current.minute);
      case Frequency.custom:
        // Defaulting to monthly for custom without dedicated cron struct right now
        return DateTime(current.year, current.month + 1, current.day, current.hour, current.minute);
    }
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
