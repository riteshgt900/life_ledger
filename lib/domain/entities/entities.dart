import 'package:uuid/uuid.dart';
import '../../core/enums/app_enums.dart';

/// Core entity: Every piece of data in the app is a LifeEvent
class LifeEvent {
  final String id;
  final DateTime eventDateTime;
  final String title;
  final String? description;
  final String category;
  final String? subcategory;
  final EventType eventType;
  final int? moodScore;
  final String? moodEmoji;
  final int? energyLevel;
  final String? notes;
  final String? locationName;
  final double? locationLat;
  final double? locationLng;
  final String? tripId;
  final bool isRecurring;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String deviceId;
  final int version;
  final int schemaVersion;
  final String? receiptImagePath;
  final List<String> tags;
  final bool isFlagged;

  // Transient / joined fields
  FinancialDetail? financialDetail;

  /// Convenience getter mapping moodScore to MoodLevel
  MoodLevel? get moodLevel {
    if (moodScore == null) return null;
    if (moodScore! <= 1) return MoodLevel.terrible;
    if (moodScore! <= 2) return MoodLevel.bad;
    if (moodScore! <= 3) return MoodLevel.neutral;
    if (moodScore! <= 4) return MoodLevel.good;
    return MoodLevel.great;
  }

  LifeEvent({
    required this.id,
    required this.eventDateTime,
    required this.title,
    this.description,
    required this.category,
    this.subcategory,
    this.eventType = EventType.general,
    this.moodScore,
    this.moodEmoji,
    this.energyLevel,
    this.notes,
    this.locationName,
    this.locationLat,
    this.locationLng,
    this.tripId,
    this.isRecurring = false,
    this.isDeleted = false,
    required this.createdAt,
    required this.updatedAt,
    required this.deviceId,
    this.version = 1,
    this.schemaVersion = 1,
    this.receiptImagePath,
    this.tags = const [],
    this.isFlagged = false,
    this.financialDetail,
  });

  /// Create a new LifeEvent with auto-generated ID and timestamps
  factory LifeEvent.create({
    required String title,
    required String category,
    required String deviceId,
    DateTime? eventDateTime,
    String? description,
    String? subcategory,
    EventType eventType = EventType.general,
    int? moodScore,
    String? moodEmoji,
    int? energyLevel,
    String? notes,
    String? locationName,
    String? tripId,
    String? receiptPath,
  }) {
    final now = DateTime.now();
    return LifeEvent(
      id: Uuid().v4(),
      eventDateTime: eventDateTime ?? now,
      title: title,
      description: description,
      category: category,
      subcategory: subcategory,
      eventType: eventType,
      moodScore: moodScore,
      moodEmoji: moodEmoji,
      energyLevel: energyLevel,
      notes: notes,
      locationName: locationName,
      tripId: tripId,
      createdAt: now,
      updatedAt: now,
      deviceId: deviceId,
      receiptImagePath: receiptPath,
    );
  }

  /// Create a copy with updated fields
  LifeEvent copyWith({
    String? title,
    DateTime? eventDateTime,
    String? description,
    String? category,
    String? subcategory,
    EventType? eventType,
    int? moodScore,
    String? moodEmoji,
    int? energyLevel,
    String? notes,
    String? locationName,
    String? tripId,
    bool? isDeleted,
    String? receiptImagePath,
    FinancialDetail? financialDetail,
    List<String>? tags,
    bool? isFlagged,
  }) {
    return LifeEvent(
      id: id,
      eventDateTime: eventDateTime ?? this.eventDateTime,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      eventType: eventType ?? this.eventType,
      moodScore: moodScore ?? this.moodScore,
      moodEmoji: moodEmoji ?? this.moodEmoji,
      energyLevel: energyLevel ?? this.energyLevel,
      notes: notes ?? this.notes,
      locationName: locationName ?? this.locationName,
      locationLat: locationLat,
      locationLng: locationLng,
      tripId: tripId ?? this.tripId,
      isRecurring: isRecurring,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      deviceId: deviceId,
      version: version + 1,
      schemaVersion: schemaVersion,
      receiptImagePath: receiptImagePath ?? this.receiptImagePath,
      financialDetail: financialDetail ?? this.financialDetail,
      tags: tags ?? this.tags,
      isFlagged: isFlagged ?? this.isFlagged,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'event_datetime': eventDateTime.millisecondsSinceEpoch,
      'title': title,
      'description': description,
      'category': category,
      'subcategory': subcategory,
      'event_type': eventType.name,
      'mood_score': moodScore,
      'mood_emoji': moodEmoji,
      'energy_level': energyLevel,
      'notes': notes,
      'location_name': locationName,
      'location_lat': locationLat,
      'location_lng': locationLng,
      'trip_id': tripId,
      'is_recurring': isRecurring ? 1 : 0,
      'is_deleted': isDeleted ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
      'device_id': deviceId,
      'version': version,
      'schema_version': schemaVersion,
      'receipt_image_path': receiptImagePath,
      'tags': tags.isEmpty ? null : tags.join(','),
      'is_flagged': isFlagged ? 1 : 0,
    };
  }

  factory LifeEvent.fromMap(Map<String, dynamic> map) {
    return LifeEvent(
      id: map['id'] as String,
      eventDateTime: DateTime.fromMillisecondsSinceEpoch(map['event_datetime'] as int),
      title: map['title'] as String,
      description: map['description'] as String?,
      category: map['category'] as String,
      subcategory: map['subcategory'] as String?,
      eventType: EventType.values.firstWhere(
        (e) => e.name == map['event_type'],
        orElse: () => EventType.general,
      ),
      moodScore: map['mood_score'] as int?,
      moodEmoji: map['mood_emoji'] as String?,
      energyLevel: map['energy_level'] as int?,
      notes: map['notes'] as String?,
      locationName: map['location_name'] as String?,
      locationLat: map['location_lat'] as double?,
      locationLng: map['location_lng'] as double?,
      tripId: map['trip_id'] as String?,
      isRecurring: (map['is_recurring'] as int?) == 1,
      isDeleted: (map['is_deleted'] as int?) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      deviceId: map['device_id'] as String,
      version: map['version'] as int? ?? 1,
      schemaVersion: map['schema_version'] as int? ?? 1,
      receiptImagePath: map['receipt_image_path'] as String?,
      tags: (map['tags'] as String?)?.split(',').where((t) => t.isNotEmpty).toList() ?? [],
      isFlagged: (map['is_flagged'] as int?) == 1,
    );
  }

  Map<String, dynamic> toJson() => toMap();
  factory LifeEvent.fromJson(Map<String, dynamic> json) => LifeEvent.fromMap(json);
}

/// Financial detail associated with a LifeEvent
class FinancialDetail {
  final String id;
  final String eventId;
  final double amount; // Stored in primary currency units (rupees)
  final String currency;
  final TransactionType transactionType;
  final String? paymentMethod;
  final String? paymentPlatform;
  final String? accountId;
  final String? toAccountId;
  final String? forPersonId;
  final bool isReimbursable;
  final bool isReimbursed;
  final double reimbursedAmount;
  final String? reimbursedBy;
  final String? linkedEventId;
  final bool isTaxRelevant;
  final String? taxCategory;

  FinancialDetail({
    required this.id,
    required this.eventId,
    required this.amount,
    this.currency = 'INR',
    required this.transactionType,
    this.paymentMethod,
    this.paymentPlatform,
    this.accountId,
    this.toAccountId,
    this.forPersonId,
    this.isReimbursable = false,
    this.isReimbursed = false,
    this.reimbursedAmount = 0,
    this.reimbursedBy,
    this.linkedEventId,
    this.isTaxRelevant = false,
    this.taxCategory,
  });

  /// Net expense after reimbursement
  double get netAmount {
    if (transactionType == TransactionType.credit) return amount;
    if (transactionType == TransactionType.transfer) return 0;
    double net = amount - reimbursedAmount;
    return net < 0 ? 0 : net;
  }

  FinancialDetail copyWith({
    bool? isReimbursed,
    double? reimbursedAmount,
    String? reimbursedBy,
    String? linkedEventId,
  }) {
    return FinancialDetail(
      id: id,
      eventId: eventId,
      amount: amount,
      currency: currency,
      transactionType: transactionType,
      paymentMethod: paymentMethod,
      paymentPlatform: paymentPlatform,
      accountId: accountId,
      toAccountId: toAccountId,
      forPersonId: forPersonId,
      isReimbursable: isReimbursable,
      isReimbursed: isReimbursed ?? this.isReimbursed,
      reimbursedAmount: reimbursedAmount ?? this.reimbursedAmount,
      reimbursedBy: reimbursedBy ?? this.reimbursedBy,
      linkedEventId: linkedEventId ?? this.linkedEventId,
      isTaxRelevant: isTaxRelevant,
      taxCategory: taxCategory,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'event_id': eventId,
      'amount': amount,
      'currency': currency,
      'transaction_type': transactionType.name,
      'payment_method': paymentMethod,
      'payment_platform': paymentPlatform,
      'account_id': accountId,
      'to_account_id': toAccountId,
      'for_person_id': forPersonId,
      'is_reimbursable': isReimbursable ? 1 : 0,
      'is_reimbursed': isReimbursed ? 1 : 0,
      'reimbursed_amount': reimbursedAmount,
      'reimbursed_by': reimbursedBy,
      'linked_event_id': linkedEventId,
      'is_tax_relevant': isTaxRelevant ? 1 : 0,
      'tax_category': taxCategory,
    };
  }

  factory FinancialDetail.fromMap(Map<String, dynamic> map) {
    return FinancialDetail(
      id: map['id'] as String,
      eventId: map['event_id'] as String,
      amount: (map['amount'] as num).toDouble(),
      currency: map['currency'] as String? ?? 'INR',
      transactionType: TransactionType.values.firstWhere(
        (e) => e.name == map['transaction_type'],
        orElse: () => TransactionType.debit,
      ),
      paymentMethod: map['payment_method'] as String?,
      paymentPlatform: map['payment_platform'] as String?,
      accountId: map['account_id'] as String?,
      toAccountId: map['to_account_id'] as String?,
      forPersonId: map['for_person_id'] as String?,
      isReimbursable: (map['is_reimbursable'] as int?) == 1,
      isReimbursed: (map['is_reimbursed'] as int?) == 1,
      reimbursedAmount: (map['reimbursed_amount'] as num?)?.toDouble() ?? 0,
      reimbursedBy: map['reimbursed_by'] as String?,
      linkedEventId: map['linked_event_id'] as String?,
      isTaxRelevant: (map['is_tax_relevant'] as int?) == 1,
      taxCategory: map['tax_category'] as String?,
    );
  }
}

/// Person entity for tracking people linked to events
class Person {
  final String id;
  final String name;
  final String? relationship;
  final String? phone;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;

  Person({
    required this.id,
    required this.name,
    this.relationship,
    this.phone,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.isDeleted = false,
  });

  factory Person.create({required String name, String? relationship, String? phone}) {
    final now = DateTime.now();
    return Person(
      id: Uuid().v4(),
      name: name,
      relationship: relationship,
      phone: phone,
      createdAt: now,
      updatedAt: now,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'relationship': relationship,
    'phone': phone,
    'notes': notes,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
    'is_deleted': isDeleted ? 1 : 0,
  };

  factory Person.fromMap(Map<String, dynamic> map) => Person(
    id: map['id'] as String,
    name: map['name'] as String,
    relationship: map['relationship'] as String?,
    phone: map['phone'] as String?,
    notes: map['notes'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    isDeleted: (map['is_deleted'] as int?) == 1,
  );
}

/// Account entity (bank accounts, wallets, cash)
class Account {
  final String id;
  final String name;
  final String accountType; // savings, current, wallet, cash, credit_card, fd
  final String? bankName;
  final double initialBalance;
  final double currentBalance;
  final String currency;
  final bool isActive;
  final double? creditLimit; // Added for Credit Cards in Phase 10C
  final DateTime createdAt;
  final DateTime updatedAt;

  Account({
    required this.id,
    required this.name,
    required this.accountType,
    this.bankName,
    this.initialBalance = 0,
    this.currentBalance = 0,
    this.currency = 'INR',
    this.isActive = true,
    this.creditLimit,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Account.create({
    required String name,
    required String accountType,
    String? bankName,
    double initialBalance = 0,
    double? creditLimit,
  }) {
    final now = DateTime.now();
    return Account(
      id: Uuid().v4(),
      name: name,
      accountType: accountType,
      bankName: bankName,
      initialBalance: initialBalance,
      currentBalance: initialBalance,
      creditLimit: creditLimit,
      createdAt: now,
      updatedAt: now,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'account_type': accountType,
    'bank_name': bankName,
    'initial_balance': initialBalance,
    'current_balance': currentBalance,
    'currency': currency,
    'is_active': isActive ? 1 : 0,
    'credit_limit': creditLimit,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
  };

  factory Account.fromMap(Map<String, dynamic> map) => Account(
    id: map['id'] as String,
    name: map['name'] as String,
    accountType: map['account_type'] as String,
    bankName: map['bank_name'] as String?,
    initialBalance: (map['initial_balance'] as num?)?.toDouble() ?? 0,
    currentBalance: (map['current_balance'] as num?)?.toDouble() ?? 0,
    currency: map['currency'] as String? ?? 'INR',
    isActive: (map['is_active'] as int?) != 0, // Defaults to true
    creditLimit: (map['credit_limit'] as num?)?.toDouble(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
  );
}

/// Event link for connecting related events
class EventLink {
  final String id;
  final String sourceEventId;
  final String targetEventId;
  final EventLinkType linkType;
  final String? notes;
  final DateTime createdAt;

  EventLink({
    required this.id,
    required this.sourceEventId,
    required this.targetEventId,
    required this.linkType,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'source_event_id': sourceEventId,
    'target_event_id': targetEventId,
    'link_type': linkType.name,
    'notes': notes,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  factory EventLink.fromMap(Map<String, dynamic> map) => EventLink(
    id: map['id'] as String,
    sourceEventId: map['source_event_id'] as String,
    targetEventId: map['target_event_id'] as String,
    linkType: EventLinkType.values.firstWhere(
      (e) => e.name == map['link_type'],
      orElse: () => EventLinkType.related,
    ),
    notes: map['notes'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
  );
}

/// Money value object for precise currency arithmetic
class Money {
  final int _amountInPaise;
  final String currency;

  Money._(this._amountInPaise, this.currency);

  factory Money.fromRupees(double rupees, {String currency = 'INR'}) {
    return Money._((rupees * 100).round(), currency);
  }

  factory Money.fromPaise(int paise, {String currency = 'INR'}) {
    return Money._(paise, currency);
  }

  factory Money.zero({String currency = 'INR'}) => Money._(0, currency);

  double get inRupees => _amountInPaise / 100.0;
  int get inPaise => _amountInPaise;

  Money operator +(Money other) => Money._(_amountInPaise + other._amountInPaise, currency);
  Money operator -(Money other) => Money._(_amountInPaise - other._amountInPaise, currency);

  bool get isZero => _amountInPaise == 0;
  bool get isPositive => _amountInPaise > 0;
  bool get isNegative => _amountInPaise < 0;

  String format({bool showSign = false}) {
    final rupees = inRupees;
    final sign = showSign && isPositive ? '+' : '';
    if (rupees == rupees.roundToDouble()) {
      return '$sign₹${_formatIndian(rupees.toInt())}';
    }
    return '$sign₹${rupees.toStringAsFixed(2)}';
  }

  String formatCompact() {
    final rupees = inRupees.abs();
    final sign = isNegative ? '-' : '';
    if (rupees >= 10000000) {
      return '$sign₹${(rupees / 10000000).toStringAsFixed(1)}Cr';
    } else if (rupees >= 100000) {
      return '$sign₹${(rupees / 100000).toStringAsFixed(1)}L';
    } else if (rupees >= 1000) {
      return '$sign₹${(rupees / 1000).toStringAsFixed(1)}K';
    }
    return format();
  }

  /// Format in Indian number system (12,34,567)
  static String _formatIndian(int number) {
    final isNeg = number < 0;
    final abs = number.abs().toString();
    if (abs.length <= 3) return isNeg ? '-$abs' : abs;

    final last3 = abs.substring(abs.length - 3);
    final remaining = abs.substring(0, abs.length - 3);
    final buffer = StringBuffer();
    for (int i = remaining.length - 1, count = 0; i >= 0; i--, count++) {
      if (count > 0 && count % 2 == 0) buffer.write(',');
      buffer.write(remaining[remaining.length - 1 - (remaining.length - 1 - i)]);
    }
    // Reverse the buffer
    final reversed = buffer.toString().split('').reversed.join('');
    final result = '$reversed,$last3';
    return isNeg ? '-$result' : result;
  }

  @override
  String toString() => format();

  @override
  bool operator ==(Object other) =>
      other is Money && _amountInPaise == other._amountInPaise && currency == other.currency;

  @override
  int get hashCode => Object.hash(_amountInPaise, currency);
}

/// Trip entity for grouping events by travel
class Trip {
  final String id;
  final String name;
  final String? destination;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? budget;
  final double totalSpent;
  final String status; // planned, active, completed
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Trip({
    required this.id,
    required this.name,
    this.destination,
    this.startDate,
    this.endDate,
    this.budget,
    this.totalSpent = 0,
    this.status = 'planned',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Trip.create({
    required String name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
  }) {
    final now = DateTime.now();
    return Trip(
      id: Uuid().v4(),
      name: name,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      budget: budget,
      createdAt: now,
      updatedAt: now,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'destination': destination,
    'start_date': startDate?.millisecondsSinceEpoch,
    'end_date': endDate?.millisecondsSinceEpoch,
    'budget': budget,
    'total_spent': totalSpent,
    'status': status,
    'notes': notes,
    'created_at': createdAt.millisecondsSinceEpoch,
    'updated_at': updatedAt.millisecondsSinceEpoch,
  };

  factory Trip.fromMap(Map<String, dynamic> map) => Trip(
    id: map['id'] as String,
    name: map['name'] as String,
    destination: map['destination'] as String?,
    startDate: map['start_date'] != null ? DateTime.fromMillisecondsSinceEpoch(map['start_date'] as int) : null,
    endDate: map['end_date'] != null ? DateTime.fromMillisecondsSinceEpoch(map['end_date'] as int) : null,
    budget: (map['budget'] as num?)?.toDouble(),
    totalSpent: (map['total_spent'] as num?)?.toDouble() ?? 0,
    status: map['status'] as String? ?? 'planned',
    notes: map['notes'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
  );
}

class AIModel {
  final String id;
  final String name;
  final int createdAt;
  final int isDeleted;

  AIModel({
    required this.id,
    required this.name,
    required this.createdAt,
    this.isDeleted = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'created_at': createdAt,
      'is_deleted': isDeleted,
    };
  }

  factory AIModel.fromMap(Map<String, dynamic> map) {
    return AIModel(
      id: map['id'],
      name: map['name'],
      createdAt: map['created_at'],
      isDeleted: map['is_deleted'] ?? 0,
    );
  }
}

class Subscription {
  final String id;
  final String name;
  final double amount;
  final String currency;
  final String category;
  final String billingCycle;
  final DateTime nextBillingDate;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.category,
    required this.billingCycle,
    required this.nextBillingDate,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'currency': currency,
      'category': category,
      'billing_cycle': billingCycle,
      'next_billing_date': nextBillingDate.millisecondsSinceEpoch,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory Subscription.fromMap(Map<String, dynamic> map) {
    return Subscription(
      id: map['id'],
      name: map['name'],
      amount: map['amount'].toDouble(),
      currency: map['currency'] ?? 'INR',
      category: map['category'],
      billingCycle: map['billing_cycle'],
      nextBillingDate: DateTime.fromMillisecondsSinceEpoch(map['next_billing_date']),
      isActive: map['is_active'] == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']),
    );
  }
}

/// Represents a recurring expense or income rule
class RecurringTransaction {
  final String id;
  final String title;
  final double amount;
  final String category;
  final Frequency frequency;
  final DateTime nextDueDate;
  final bool isActive;
  final bool isIncome; // true = salary/credit, false = expense/debit

  RecurringTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.frequency,
    required this.nextDueDate,
    this.isActive = true,
    this.isIncome = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'frequency': frequency.name,
      'next_due_date': nextDueDate.millisecondsSinceEpoch,
      'is_active': isActive ? 1 : 0,
      'is_income': isIncome ? 1 : 0,
    };
  }

  factory RecurringTransaction.fromMap(Map<String, dynamic> map) {
    return RecurringTransaction(
      id: map['id'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      category: map['category'],
      frequency: Frequency.values.firstWhere(
        (e) => e.name == map['frequency'],
        orElse: () => Frequency.monthly,
      ),
      nextDueDate: DateTime.fromMillisecondsSinceEpoch(map['next_due_date']),
      isActive: map['is_active'] == 1,
      isIncome: (map['is_income'] as int? ?? 0) == 1,
    );
  }
}

/// Represents a bill split transaction
class SplitTransaction {
  final String id;
  final String transactionId;
  final String personName;
  final double shareAmount;
  final bool isSettled;

  SplitTransaction({
    required this.id,
    required this.transactionId,
    required this.personName,
    required this.shareAmount,
    this.isSettled = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'person_name': personName,
      'share_amount': shareAmount,
      'is_settled': isSettled ? 1 : 0,
    };
  }

  factory SplitTransaction.fromMap(Map<String, dynamic> map) => SplitTransaction(
    id: map['id'] as String,
    transactionId: map['transaction_id'] as String,
    personName: map['person_name'] as String,
    shareAmount: (map['share_amount'] as num).toDouble(),
    isSettled: (map['is_settled'] as int) == 1,
  );
}

/// Wealth & Investments Entity
class Investment {
  final String id;
  final String name;
  final String assetClass; // mutual_fund, stock, fd, crypto, real_estate, etc.
  final double investedAmount;
  final double currentValue;
  final DateTime? maturityDate;
  final String? notes;

  Investment({
    required this.id,
    required this.name,
    required this.assetClass,
    required this.investedAmount,
    required this.currentValue,
    this.maturityDate,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'asset_class': assetClass,
    'invested_amount': investedAmount,
    'current_value': currentValue,
    'maturity_date': maturityDate?.millisecondsSinceEpoch,
    'notes': notes,
  };

  factory Investment.fromMap(Map<String, dynamic> map) => Investment(
    id: map['id'] as String,
    name: map['name'] as String,
    assetClass: map['asset_class'] as String,
    investedAmount: (map['invested_amount'] as num).toDouble(),
    currentValue: (map['current_value'] as num).toDouble(),
    maturityDate: map['maturity_date'] != null ? DateTime.fromMillisecondsSinceEpoch(map['maturity_date'] as int) : null,
    notes: map['notes'] as String?,
  );
}

// ==========================================
// PHASE 11: HEALTH, FITNESS & NUTRITION
// ==========================================

/// Health Metric Entity
class HealthMetric {
  final String id;
  final DateTime date;
  final double? weight;
  final double? bodyFat;
  final int? waterIntake; // in ml

  HealthMetric({
    required this.id,
    required this.date,
    this.weight,
    this.bodyFat,
    this.waterIntake,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date_ms': date.millisecondsSinceEpoch,
    'weight': weight,
    'body_fat': bodyFat,
    'water_intake': waterIntake,
  };

  factory HealthMetric.fromMap(Map<String, dynamic> map) => HealthMetric(
    id: map['id'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
    weight: (map['weight'] as num?)?.toDouble(),
    bodyFat: (map['body_fat'] as num?)?.toDouble(),
    waterIntake: map['water_intake'] as int?,
  );
}

/// Fitness Log Entity
class FitnessLog {
  final String id;
  final DateTime date;
  final String activityType; 
  final int durationMins;
  final int? caloriesBurned;
  final String? intensity; // Low, Medium, High
  final String? notes;

  FitnessLog({
    required this.id,
    required this.date,
    required this.activityType,
    required this.durationMins,
    this.caloriesBurned,
    this.intensity,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date_ms': date.millisecondsSinceEpoch,
    'activity_type': activityType,
    'duration_mins': durationMins,
    'calories_burned': caloriesBurned,
    'intensity': intensity,
    'notes': notes,
  };

  factory FitnessLog.fromMap(Map<String, dynamic> map) => FitnessLog(
    id: map['id'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
    activityType: map['activity_type'] as String,
    durationMins: map['duration_mins'] as int,
    caloriesBurned: map['calories_burned'] as int?,
    intensity: map['intensity'] as String?,
    notes: map['notes'] as String?,
  );
}

/// Nutrition Log Entity
class NutritionLog {
  final String id;
  final DateTime date;
  final String mealType; // Breakfast, Lunch, Dinner, Snack
  final String foodName;
  final int calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final String? barcode;

  NutritionLog({
    required this.id,
    required this.date,
    required this.mealType,
    required this.foodName,
    required this.calories,
    this.protein,
    this.carbs,
    this.fat,
    this.barcode,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date_ms': date.millisecondsSinceEpoch,
    'meal_type': mealType,
    'food_name': foodName,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'barcode': barcode,
  };

  factory NutritionLog.fromMap(Map<String, dynamic> map) => NutritionLog(
    id: map['id'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
    mealType: map['meal_type'] as String,
    foodName: map['food_name'] as String,
    calories: map['calories'] as int,
    protein: (map['protein'] as num?)?.toDouble(),
    carbs: (map['carbs'] as num?)?.toDouble(),
    fat: (map['fat'] as num?)?.toDouble(),
    barcode: map['barcode'] as String?,
  );
}

// ==========================================
// PHASE 12: SLEEP, MIND & EMOTIONAL WELL-BEING
// ==========================================

/// Sleep Log Entity
class SleepLog {
  final String id;
  final DateTime date;
  final DateTime bedtime;
  final DateTime wakeTime;
  final int durationMins;
  final int quality; // 1-10 string mapped to int
  final String? notes;

  SleepLog({
    required this.id,
    required this.date,
    required this.bedtime,
    required this.wakeTime,
    required this.durationMins,
    required this.quality,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date_ms': date.millisecondsSinceEpoch,
    'bedtime_ms': bedtime.millisecondsSinceEpoch,
    'wake_time_ms': wakeTime.millisecondsSinceEpoch,
    'duration_mins': durationMins,
    'quality': quality,
    'notes': notes,
  };

  factory SleepLog.fromMap(Map<String, dynamic> map) => SleepLog(
    id: map['id'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
    bedtime: DateTime.fromMillisecondsSinceEpoch(map['bedtime_ms'] as int),
    wakeTime: DateTime.fromMillisecondsSinceEpoch(map['wake_time_ms'] as int),
    durationMins: map['duration_mins'] as int,
    quality: map['quality'] as int,
    notes: map['notes'] as String?,
  );
}

/// Mood Entry Entity
class MoodEntry {
  final String id;
  final DateTime date;
  final int moodScore; // 1-5 (Terrible - Excellent)
  final String? emotionTags; // Comma-separated emotions
  final String? notes;

  MoodEntry({
    required this.id,
    required this.date,
    required this.moodScore,
    this.emotionTags,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date_ms': date.millisecondsSinceEpoch,
    'mood_score': moodScore,
    'emotion_tags': emotionTags,
    'notes': notes,
  };

  factory MoodEntry.fromMap(Map<String, dynamic> map) => MoodEntry(
    id: map['id'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
    moodScore: map['mood_score'] as int,
    emotionTags: map['emotion_tags'] as String?,
    notes: map['notes'] as String?,
  );
}

/// Journal Entry Entity
class JournalEntry {
  final String id;
  final DateTime date;
  final String content;
  final String? photoPath; // Path to local attachment
  final String entryType; // Gratitude, Free

  JournalEntry({
    required this.id,
    required this.date,
    required this.content,
    this.photoPath,
    required this.entryType,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date_ms': date.millisecondsSinceEpoch,
    'content': content,
    'photo_path': photoPath,
    'entry_type': entryType,
  };

  factory JournalEntry.fromMap(Map<String, dynamic> map) => JournalEntry(
    id: map['id'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
    content: map['content'] as String,
    photoPath: map['photo_path'] as String?,
    entryType: map['entry_type'] as String,
  );
}

/// Mindfulness Log Entity
class MindfulnessLog {
  final String id;
  final DateTime date;
  final String type; // breathing, meditation
  final int durationMins;

  MindfulnessLog({
    required this.id,
    required this.date,
    required this.type,
    required this.durationMins,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date_ms': date.millisecondsSinceEpoch,
    'type': type,
    'duration_mins': durationMins,
  };

  factory MindfulnessLog.fromMap(Map<String, dynamic> map) => MindfulnessLog(
    id: map['id'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
    type: map['type'] as String,
    durationMins: map['duration_mins'] as int,
  );
}

/// Caffeine Log Entity
class CaffeineLog {
  final String id;
  final DateTime datetime;
  final String drinkType;
  final int caffeineMg;

  CaffeineLog({
    required this.id,
    required this.datetime,
    required this.drinkType,
    required this.caffeineMg,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'datetime_ms': datetime.millisecondsSinceEpoch,
    'drink_type': drinkType,
    'caffeine_mg': caffeineMg,
  };

  factory CaffeineLog.fromMap(Map<String, dynamic> map) => CaffeineLog(
    id: map['id'] as String,
    datetime: DateTime.fromMillisecondsSinceEpoch(map['datetime_ms'] as int),
    drinkType: map['drink_type'] as String,
    caffeineMg: map['caffeine_mg'] as int,
  );
}

/// Energy Log Entity
class EnergyLog {
  final String id;
  final DateTime datetime;
  final int level; // 1-5

  EnergyLog({
    required this.id,
    required this.datetime,
    required this.level,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'datetime_ms': datetime.millisecondsSinceEpoch,
    'level': level,
  };

  factory EnergyLog.fromMap(Map<String, dynamic> map) => EnergyLog(
    id: map['id'] as String,
    datetime: DateTime.fromMillisecondsSinceEpoch(map['datetime_ms'] as int),
    level: map['level'] as int,
  );
}

// ==========================================
// PHASE 13: TIME, PRODUCTIVITY & HABITS
// ==========================================

/// Time Log Entity
class TimeLog {
  final String id;
  final DateTime date;
  final String activityName;
  final String category;
  final int durationMins;

  TimeLog({
    required this.id,
    required this.date,
    required this.activityName,
    required this.category,
    required this.durationMins,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date_ms': date.millisecondsSinceEpoch,
    'activity_name': activityName,
    'category': category,
    'duration_mins': durationMins,
  };

  factory TimeLog.fromMap(Map<String, dynamic> map) => TimeLog(
    id: map['id'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
    activityName: map['activity_name'] as String,
    category: map['category'] as String,
    durationMins: map['duration_mins'] as int,
  );
}

/// Habit Entity
class Habit {
  final String id;
  final String name;
  final String frequency; // daily, weekly
  final DateTime startDate;
  final String? iconString;
  // Store as int for DB using colorInt instead

  final int colorInt;
  
  Habit({
    required this.id,
    required this.name,
    required this.frequency,
    required this.startDate,
    this.iconString,
    this.colorInt = 0xFF4F8EF7,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'frequency': frequency,
    'start_date_ms': startDate.millisecondsSinceEpoch,
    'icon_string': iconString,
    'color_int': colorInt,
  };

  factory Habit.fromMap(Map<String, dynamic> map) => Habit(
    id: map['id'] as String,
    name: map['name'] as String,
    frequency: map['frequency'] as String,
    startDate: DateTime.fromMillisecondsSinceEpoch(map['start_date_ms'] as int),
    iconString: map['icon_string'] as String?,
    colorInt: map['color_int'] as int? ?? 0xFF4F8EF7,
  );
}

/// Habit Completion Entity
class HabitCompletion {
  final String id;
  final String habitId;
  final DateTime date;

  HabitCompletion({
    required this.id,
    required this.habitId,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'habit_id': habitId,
    'date_ms': date.millisecondsSinceEpoch,
  };

  factory HabitCompletion.fromMap(Map<String, dynamic> map) => HabitCompletion(
    id: map['id'] as String,
    habitId: map['habit_id'] as String,
    date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
  );
}

/// Vision Board Item Entity
class VisionBoardItem {
  final String id;
  final String title;
  final String description;
  final String? imagePath;
  final DateTime? targetDate;

  VisionBoardItem({
    required this.id,
    required this.title,
    required this.description,
    this.imagePath,
    this.targetDate,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'image_path': imagePath,
    'target_date_ms': targetDate?.millisecondsSinceEpoch,
  };

  factory VisionBoardItem.fromMap(Map<String, dynamic> map) => VisionBoardItem(
    id: map['id'] as String,
    title: map['title'] as String,
    description: map['description'] as String,
    imagePath: map['image_path'] as String?,
    targetDate: map['target_date_ms'] != null ? DateTime.fromMillisecondsSinceEpoch(map['target_date_ms'] as int) : null,
  );
}

// ==========================================
// PHASE 14A: LEARNING, CAREER & HOME
// ==========================================

class LearningLog {
  final String id;
  final DateTime date;
  final String topic;
  final int durationMins;
  final String? notes;
  LearningLog({required this.id, required this.date, required this.topic, required this.durationMins, this.notes});
  Map<String, dynamic> toMap() => {'id': id, 'date_ms': date.millisecondsSinceEpoch, 'topic': topic, 'duration_mins': durationMins, 'notes': notes};
  factory LearningLog.fromMap(Map<String, dynamic> map) => LearningLog(id: map['id'] as String, date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int), topic: map['topic'] as String, durationMins: map['duration_mins'] as int, notes: map['notes'] as String?);
}

class CareerEvent {
  final String id;
  final DateTime date;
  final String title;
  final String type; // promotion, interview, achievement, etc.
  final String? notes;
  CareerEvent({required this.id, required this.date, required this.title, required this.type, this.notes});
  Map<String, dynamic> toMap() => {'id': id, 'date_ms': date.millisecondsSinceEpoch, 'title': title, 'type': type, 'notes': notes};
  factory CareerEvent.fromMap(Map<String, dynamic> map) => CareerEvent(id: map['id'] as String, date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int), title: map['title'] as String, type: map['type'] as String, notes: map['notes'] as String?);
}

class HomeTask {
  final String id;
  final String title;
  final String category; // Maintenance, Repair, Purchase
  final DateTime dueDate;
  final bool isCompleted;
  final String? notes;
  HomeTask({required this.id, required this.title, required this.category, required this.dueDate, this.isCompleted = false, this.notes});
  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'category': category, 'due_date_ms': dueDate.millisecondsSinceEpoch, 'is_completed': isCompleted ? 1 : 0, 'notes': notes};
  factory HomeTask.fromMap(Map<String, dynamic> map) => HomeTask(id: map['id'] as String, title: map['title'] as String, category: map['category'] as String, dueDate: DateTime.fromMillisecondsSinceEpoch(map['due_date_ms'] as int), isCompleted: (map['is_completed'] as int) == 1, notes: map['notes'] as String?);
}

class VehicleLog {
  final String id;
  final DateTime date;
  final String vehicleName;
  final String logType; // Service, Fuel, Insurance, Registration
  final double? cost;
  final String? notes;
  VehicleLog({required this.id, required this.date, required this.vehicleName, required this.logType, this.cost, this.notes});
  Map<String, dynamic> toMap() => {'id': id, 'date_ms': date.millisecondsSinceEpoch, 'vehicle_name': vehicleName, 'log_type': logType, 'cost': cost, 'notes': notes};
  factory VehicleLog.fromMap(Map<String, dynamic> map) => VehicleLog(id: map['id'] as String, date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int), vehicleName: map['vehicle_name'] as String, logType: map['log_type'] as String, cost: (map['cost'] as num?)?.toDouble(), notes: map['notes'] as String?);
}

// ==========================================
// PHASE 14B: TRAVEL LEDGER EXPANSION
// ==========================================

class PackingItem {
  final String id;
  final String tripId;
  final String name;
  final String category;
  final bool isPacked;
  PackingItem({required this.id, required this.tripId, required this.name, required this.category, this.isPacked = false});
  Map<String, dynamic> toMap() => {'id': id, 'trip_id': tripId, 'name': name, 'category': category, 'is_packed': isPacked ? 1 : 0};
  factory PackingItem.fromMap(Map<String, dynamic> map) => PackingItem(id: map['id'] as String, tripId: map['trip_id'] as String, name: map['name'] as String, category: map['category'] as String, isPacked: (map['is_packed'] as int) == 1);
}

class ForexRate {
  final String id;
  final String fromCurrency;
  final String toCurrency;
  final double rate;
  final DateTime recordedAt;
  ForexRate({required this.id, required this.fromCurrency, required this.toCurrency, required this.rate, required this.recordedAt});
  Map<String, dynamic> toMap() => {'id': id, 'from_currency': fromCurrency, 'to_currency': toCurrency, 'rate': rate, 'recorded_at_ms': recordedAt.millisecondsSinceEpoch};
  factory ForexRate.fromMap(Map<String, dynamic> map) => ForexRate(id: map['id'] as String, fromCurrency: map['from_currency'] as String, toCurrency: map['to_currency'] as String, rate: (map['rate'] as num).toDouble(), recordedAt: DateTime.fromMillisecondsSinceEpoch(map['recorded_at_ms'] as int));
}

class TripDay {
  final String id;
  final String tripId;
  final DateTime date;
  final String? plan;
  final String? notes;
  TripDay({required this.id, required this.tripId, required this.date, this.plan, this.notes});
  Map<String, dynamic> toMap() => {'id': id, 'trip_id': tripId, 'date_ms': date.millisecondsSinceEpoch, 'plan': plan, 'notes': notes};
  factory TripDay.fromMap(Map<String, dynamic> map) => TripDay(id: map['id'] as String, tripId: map['trip_id'] as String, date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int), plan: map['plan'] as String?, notes: map['notes'] as String?);
}

// ==========================================
// PHASE 15: DOCUMENT VAULT & RELATIONSHIPS
// ==========================================

class VaultDocument {
  final String id;
  final String title;
  final String category; // Passport, Insurance, Property, Medical, etc.
  final String filePath;
  final DateTime? expiryDate;
  final DateTime addedAt;
  VaultDocument({required this.id, required this.title, required this.category, required this.filePath, this.expiryDate, required this.addedAt});
  Map<String, dynamic> toMap() => {'id': id, 'title': title, 'category': category, 'file_path': filePath, 'expiry_date_ms': expiryDate?.millisecondsSinceEpoch, 'added_at_ms': addedAt.millisecondsSinceEpoch};
  factory VaultDocument.fromMap(Map<String, dynamic> map) => VaultDocument(id: map['id'] as String, title: map['title'] as String, category: map['category'] as String, filePath: map['file_path'] as String, expiryDate: map['expiry_date_ms'] != null ? DateTime.fromMillisecondsSinceEpoch(map['expiry_date_ms'] as int) : null, addedAt: DateTime.fromMillisecondsSinceEpoch(map['added_at_ms'] as int));
}

class GiftLog {
  final String id;
  final String personName;
  final String occasion;
  final String giftDescription;
  final double? cost;
  final DateTime date;
  GiftLog({required this.id, required this.personName, required this.occasion, required this.giftDescription, this.cost, required this.date});
  Map<String, dynamic> toMap() => {'id': id, 'person_name': personName, 'occasion': occasion, 'gift_description': giftDescription, 'cost': cost, 'date_ms': date.millisecondsSinceEpoch};
  factory GiftLog.fromMap(Map<String, dynamic> map) => GiftLog(id: map['id'] as String, personName: map['person_name'] as String, occasion: map['occasion'] as String, giftDescription: map['gift_description'] as String, cost: (map['cost'] as num?)?.toDouble(), date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int));
}

// ==========================================
// PHASE 16: SUBSCRIPTIONS & SHOPPING INTELLIGENCE
// ==========================================

class WishlistItem {
  final String id;
  final String name;
  final String? url;
  final double? targetPrice;
  final String? notes;
  final bool isPurchased;
  WishlistItem({required this.id, required this.name, this.url, this.targetPrice, this.notes, this.isPurchased = false});
  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'url': url, 'target_price': targetPrice, 'notes': notes, 'is_purchased': isPurchased ? 1 : 0};
  factory WishlistItem.fromMap(Map<String, dynamic> map) => WishlistItem(id: map['id'] as String, name: map['name'] as String, url: map['url'] as String?, targetPrice: (map['target_price'] as num?)?.toDouble(), notes: map['notes'] as String?, isPurchased: (map['is_purchased'] as int) == 1);
}

class ReturnTracker {
  final String id;
  final String itemName;
  final String storeName;
  final double amount;
  final DateTime purchaseDate;
  final DateTime returnDeadline;
  final bool isReturned;
  ReturnTracker({required this.id, required this.itemName, required this.storeName, required this.amount, required this.purchaseDate, required this.returnDeadline, this.isReturned = false});
  Map<String, dynamic> toMap() => {'id': id, 'item_name': itemName, 'store_name': storeName, 'amount': amount, 'purchase_date_ms': purchaseDate.millisecondsSinceEpoch, 'return_deadline_ms': returnDeadline.millisecondsSinceEpoch, 'is_returned': isReturned ? 1 : 0};
  factory ReturnTracker.fromMap(Map<String, dynamic> map) => ReturnTracker(id: map['id'] as String, itemName: map['item_name'] as String, storeName: map['store_name'] as String, amount: (map['amount'] as num).toDouble(), purchaseDate: DateTime.fromMillisecondsSinceEpoch(map['purchase_date_ms'] as int), returnDeadline: DateTime.fromMillisecondsSinceEpoch(map['return_deadline_ms'] as int), isReturned: (map['is_returned'] as int) == 1);
}
