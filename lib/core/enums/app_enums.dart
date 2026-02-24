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
  terrible(1, '😫', 'Terrible'),
  bad(2, '😢', 'Bad'),
  poor(3, '😞', 'Poor'),
  belowAverage(4, '😕', 'Below Average'),
  neutral(5, '😐', 'Neutral'),
  okay(6, '🙂', 'Okay'),
  good(7, '😊', 'Good'),
  great(8, '😄', 'Great'),
  excellent(9, '🤩', 'Excellent'),
  amazing(10, '🥳', 'Amazing');

  final int score;
  final String emoji;
  final String label;

  const MoodLevel(this.score, this.emoji, this.label);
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
