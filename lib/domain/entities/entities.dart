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

  // Transient / joined fields
  FinancialDetail? financialDetail;
  List<String>? tagIds;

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
    this.financialDetail,
    this.tagIds,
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
      tagIds: tagIds,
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
    required this.createdAt,
    required this.updatedAt,
  });

  factory Account.create({
    required String name,
    required String accountType,
    String? bankName,
    double initialBalance = 0,
  }) {
    final now = DateTime.now();
    return Account(
      id: Uuid().v4(),
      name: name,
      accountType: accountType,
      bankName: bankName,
      initialBalance: initialBalance,
      currentBalance: initialBalance,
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
    isActive: (map['is_active'] as int?) == 1,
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
