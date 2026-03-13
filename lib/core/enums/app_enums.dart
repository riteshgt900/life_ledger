import 'package:flutter/material.dart';

/// Event types for the Life Ledger application
enum EventType {
  expense,
  income,
  transfer,
  investment,
  journal,
  mood,
  health,
  career,
  learning,
  relationship,
  trip,
  loanPayment,
  reimbursement,
  refund,
  general;

  String get label {
    switch (this) {
      case EventType.expense: return 'Expense';
      case EventType.income: return 'Income';
      case EventType.transfer: return 'Transfer';
      case EventType.investment: return 'Investment';
      case EventType.journal: return 'Journal';
      case EventType.mood: return 'Mood';
      case EventType.health: return 'Health';
      case EventType.career: return 'Career';
      case EventType.learning: return 'Learning';
      case EventType.relationship: return 'Relationship';
      case EventType.trip: return 'Trip';
      case EventType.loanPayment: return 'Loan Payment';
      case EventType.reimbursement: return 'Reimbursement';
      case EventType.refund: return 'Refund';
      case EventType.general: return 'General';
    }
  }

  bool get isFinancial => [
    EventType.expense,
    EventType.income,
    EventType.transfer,
    EventType.investment,
    EventType.loanPayment,
    EventType.reimbursement,
    EventType.refund,
  ].contains(this);
}

/// Transaction types
enum TransactionType {
  debit,
  credit,
  transfer;

  String get label {
    switch (this) {
      case TransactionType.debit: return 'Debit';
      case TransactionType.credit: return 'Credit';
      case TransactionType.transfer: return 'Transfer';
    }
  }
}

/// Mood levels
enum MoodLevel {
  terrible(1, Icons.sentiment_very_dissatisfied, 'Terrible'),
  bad(2, Icons.sentiment_dissatisfied, 'Bad'),
  poor(3, Icons.sentiment_dissatisfied, 'Poor'),
  belowAverage(4, Icons.sentiment_neutral, 'Below Average'),
  neutral(5, Icons.sentiment_neutral, 'Neutral'),
  okay(6, Icons.sentiment_satisfied, 'Okay'),
  good(7, Icons.sentiment_satisfied, 'Good'),
  great(8, Icons.sentiment_satisfied_alt, 'Great'),
  excellent(9, Icons.sentiment_very_satisfied, 'Excellent'),
  amazing(10, Icons.sentiment_very_satisfied, 'Amazing');

  final int score;
  final IconData icon;
  final String label;

  const MoodLevel(this.score, this.icon, this.label);
}

/// Link types between events  
enum EventLinkType {
  reimbursement,
  refund,
  transferPair,
  tripExpense,
  followUp,
  related,
  reversal;

  String get label {
    switch (this) {
      case EventLinkType.reimbursement: return 'Reimbursement';
      case EventLinkType.refund: return 'Refund';
      case EventLinkType.transferPair: return 'Transfer Pair';
      case EventLinkType.tripExpense: return 'Trip Expense';
      case EventLinkType.followUp: return 'Follow Up';
      case EventLinkType.related: return 'Related';
      case EventLinkType.reversal: return 'Reversal';
    }
  }
}

/// Frequency types for recurring transactions
enum Frequency {
  daily,
  weekly,
  monthly,
  yearly,
  custom;

  String get label {
    switch (this) {
      case Frequency.daily: return 'Daily';
      case Frequency.weekly: return 'Weekly';
      case Frequency.monthly: return 'Monthly';
      case Frequency.yearly: return 'Yearly';
      case Frequency.custom: return 'Custom';
    }
  }
}
