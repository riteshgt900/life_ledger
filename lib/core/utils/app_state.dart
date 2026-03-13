import 'package:life_ledger/core/theme/color_tokens.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/entities.dart';
import '../../core/enums/app_enums.dart';
import '../../infrastructure/database/app_database.dart';
import '../../core/constants/category_constants.dart';
import '../theme/app_theme.dart';
import '../services/secure_storage_service.dart';
import '../services/notification_service.dart';
import '../services/permission_service.dart';
import '../services/recurring_engine_service.dart';

class AppState extends ChangeNotifier {
  final AppDatabase _db = AppDatabase();

  // Current navigation state
  DateTime _selectedDate = DateTime.now();
  int _currentTabIndex = 0;

  // Cached data
  List<LifeEvent> _todayEvents = [];
  List<LifeEvent> _monthEvents = [];
  List<LifeEvent> _allEvents = [];
  Map<String, double> _monthlySummary = {'income': 0, 'expense': 0};
  List<Map<String, dynamic>> _categoryBreakdown = [];
  List<Person> _persons = [];
  List<Account> _accounts = [];
  List<Trip> _trips = [];
  List<Map<String, dynamic>> _budgets = [];
  Map<String, double> _monthlySpentByCategory = {};
  List<Map<String, dynamic>> _savingsGoals = [];
  List<Map<String, dynamic>> _last6MonthsSummary = [];
  List<Map<String, dynamic>> _billReminders = [];
  Map<int, double> _dailySpending = {};
  int _heatmapYear = DateTime.now().year;
  int _heatmapMonth = DateTime.now().month;
  int _totalEventCount = 0;
  bool _isLoading = false;
  List<AIModel> _aiModels = [];
  String _currentThemePreset = 'midnight';
  bool _oledMode = false;
  String _selectedFont = 'inter';
  bool _scheduleEnabled = false;
  List<Map<String, dynamic>> _scheduleRules = [];
  Map<String, int> _customThemeColors = {};
  int _currentStreak = 0;
  int _bestStreak = 0;
  bool _showPerformanceOverlay = false;
  List<Investment> _investments = [];
  HealthMetric? _todayHealthMetric;
  List<FitnessLog> _todayFitnessLogs = [];
  List<NutritionLog> _todayNutritionLogs = [];
  SleepLog? _todaySleepLog;
  List<MoodEntry> _todayMoodEntries = [];
  List<JournalEntry> _todayJournalEntries = [];
  List<MindfulnessLog> _todayMindfulnessLogs = [];
  List<CaffeineLog> _todayCaffeineLogs = [];
  List<EnergyLog> _todayEnergyLogs = [];

  // Phase 13 Data
  List<TimeLog> _todayTimeLogs = [];
  List<Habit> _habits = [];
  List<HabitCompletion> _todayHabitCompletions = [];
  List<VisionBoardItem> _visionBoardItems = [];

  // Phase 14A Data
  List<LearningLog> _learningLogs = [];
  List<CareerEvent> _careerEvents = [];
  List<HomeTask> _homeTasks = [];
  List<VehicleLog> _vehicleLogs = [];

  // Phase 14B Data
  final List<PackingItem> _packingItems = [];
  List<ForexRate> _forexRates = [];
  final List<TripDay> _tripDays = [];

  // Phase 15 Data
  List<VaultDocument> _vaultDocuments = [];
  List<GiftLog> _giftLogs = [];

  // Phase 16 Data
  List<WishlistItem> _wishlistItems = [];
  List<ReturnTracker> _returnTrackers = [];

  // Getters
  DateTime get selectedDate => _selectedDate;
  int get currentTabIndex => _currentTabIndex;
  List<LifeEvent> get todayEvents => _todayEvents;
  List<LifeEvent> get monthEvents => _monthEvents;
  List<LifeEvent> get allEvents => _allEvents;
  Map<String, double> get monthlySummary => _monthlySummary;
  List<Map<String, dynamic>> get categoryBreakdown => _categoryBreakdown;
  List<Person> get persons => _persons;
  List<Account> get accounts => _accounts;
  List<Trip> get trips => _trips;
  List<Map<String, dynamic>> get budgets => _budgets;
  Map<String, double> get monthlySpentByCategory => _monthlySpentByCategory;
  List<Map<String, dynamic>> get savingsGoals => _savingsGoals;
  List<Map<String, dynamic>> get last6MonthsSummary => _last6MonthsSummary;
  List<Map<String, dynamic>> get billReminders => _billReminders;
  Map<int, double> get dailySpending => _dailySpending;

  // Aliases for compatibility
  Map<String, double> get monthlyCategoryExpenses => _monthlySpentByCategory;

  int get heatmapYear => _heatmapYear;
  int get heatmapMonth => _heatmapMonth;
  int get totalEventCount => _totalEventCount;
  bool get isLoading => _isLoading;
  List<AIModel> get aiModels => _aiModels;
  String get currentThemePreset => _currentThemePreset;
  bool get oledMode => _oledMode;
  String get selectedFont => _selectedFont;
  bool get scheduleEnabled => _scheduleEnabled;
  List<Map<String, dynamic>> get scheduleRules =>
      List.unmodifiable(_scheduleRules);
  Map<String, int> get customThemeColors =>
      Map.unmodifiable(_customThemeColors);
  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;
  bool get showPerformanceOverlay => _showPerformanceOverlay;
  List<Investment> get investments => _investments;
  HealthMetric? get todayHealthMetric => _todayHealthMetric;
  List<FitnessLog> get todayFitnessLogs => _todayFitnessLogs;
  List<NutritionLog> get todayNutritionLogs => _todayNutritionLogs;
  SleepLog? get todaySleepLog => _todaySleepLog;
  List<MoodEntry> get todayMoodEntries => _todayMoodEntries;
  List<JournalEntry> get todayJournalEntries => _todayJournalEntries;
  List<MindfulnessLog> get todayMindfulnessLogs => _todayMindfulnessLogs;
  List<CaffeineLog> get todayCaffeineLogs => _todayCaffeineLogs;
  List<EnergyLog> get todayEnergyLogs => _todayEnergyLogs;
  List<TimeLog> get todayTimeLogs => _todayTimeLogs;
  List<Habit> get habits => _habits;
  List<HabitCompletion> get todayHabitCompletions => _todayHabitCompletions;
  List<VisionBoardItem> get visionBoardItems => _visionBoardItems;
  // Phase 14A
  List<LearningLog> get learningLogs => _learningLogs;
  List<CareerEvent> get careerEvents => _careerEvents;
  List<HomeTask> get homeTasks => _homeTasks;
  List<VehicleLog> get vehicleLogs => _vehicleLogs;
  // Phase 14B
  List<PackingItem> get packingItems => _packingItems;
  List<ForexRate> get forexRates => _forexRates;
  List<TripDay> get tripDays => _tripDays;
  // Phase 15
  List<VaultDocument> get vaultDocuments => _vaultDocuments;
  List<GiftLog> get giftLogs => _giftLogs;
  // Phase 16
  List<WishlistItem> get wishlistItems => _wishlistItems;
  List<ReturnTracker> get returnTrackers => _returnTrackers;
  double get netWorth => _calculateNetWorth();

  String get deviceId => 'device_${Platform.operatingSystem}';

  double get monthlyIncome => _monthlySummary['income'] ?? 0;
  double get monthlyExpense => _monthlySummary['expense'] ?? 0;
  double get monthlySavings => monthlyIncome - monthlyExpense;

  double _calculateNetWorth() {
    double nw = 0;
    // Positive accounts
    for (var acc in _accounts) {
      if (acc.accountType == 'credit_card' || acc.accountType == 'loan') {
        nw -= acc.currentBalance.abs();
      } else {
        nw += acc.currentBalance;
      }
    }
    // Investments
    for (var inv in _investments) {
      nw += inv.currentValue;
    }
    return nw;
  }

  /// Initialize the app state
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _currentThemePreset = await SecureStorageService.instance.getThemePreset();
    if (_currentThemePreset == 'custom') {
      final customColors = await SecureStorageService.instance
          .getCustomThemeColors();
      if (customColors != null && customColors.isNotEmpty) {
        _customThemeColors = customColors;
        AnalysisColors.applyCustomTheme(customColors);
      } else {
        AnalysisColors.applyPreset('midnight');
        _currentThemePreset = 'midnight';
      }
    } else {
      AnalysisColors.applyPreset(_currentThemePreset);
    }
    // Load OLED mode
    final prefs = await SharedPreferences.getInstance();
    _oledMode = prefs.getBool('oled_mode') ?? false;
    if (_oledMode) AnalysisColors.applyOledOverride();
    // Load font
    _selectedFont = prefs.getString('selected_font') ?? 'inter';
    AppTheme.selectedFont = _selectedFont; // sync static field on startup
    // Load schedule
    _scheduleEnabled = prefs.getBool('schedule_enabled') ?? false;
    final rulesJson = prefs.getString('schedule_rules');
    if (rulesJson != null) {
      try {
        final decoded = jsonDecode(rulesJson) as List<dynamic>;
        _scheduleRules = decoded.cast<Map<String, dynamic>>();
      } catch (_) {
        _scheduleRules = [];
      }
    }

    try { await _updateStreaks(); } catch (e) { debugPrint('AppState Error: _updateStreaks: $e'); }

    try { await _loadDayData(); } catch (e) { debugPrint('AppState Error: _loadDayData: $e'); }
    try { await _loadMonthData(); } catch (e) { debugPrint('AppState Error: _loadMonthData: $e'); }
    try { await _loadAllEvents(); } catch (e) { debugPrint('AppState Error: _loadAllEvents: $e'); }
    try { await _loadPersons(); } catch (e) { debugPrint('AppState Error: _loadPersons: $e'); }
    try { await _loadAccounts(); } catch (e) { debugPrint('AppState Error: _loadAccounts: $e'); }
    try { await _loadTrips(); } catch (e) { debugPrint('AppState Error: _loadTrips: $e'); }
    try { await _loadBudgets(); } catch (e) { debugPrint('AppState Error: _loadBudgets: $e'); }
    try { await _loadSavingsGoals(); } catch (e) { debugPrint('AppState Error: _loadSavingsGoals: $e'); }
    try { await _loadLast6Months(); } catch (e) { debugPrint('AppState Error: _loadLast6Months: $e'); }
    try { await _loadBillReminders(); } catch (e) { debugPrint('AppState Error: _loadBillReminders: $e'); }
    try { await _loadDailySpending(); } catch (e) { debugPrint('AppState Error: _loadDailySpending: $e'); }
    try { await _loadAIModels(); } catch (e) { debugPrint('AppState Error: _loadAIModels: $e'); }
    try { await _loadInvestments(); } catch (e) { debugPrint('AppState Error: _loadInvestments: $e'); }
    try { await _loadHealthData(); } catch (e) { debugPrint('AppState Error: _loadHealthData: $e'); }
    try { await _loadMindData(); } catch (e) { debugPrint('AppState Error: _loadMindData: $e'); }
    try { await _loadTimeAndHabitsData(); } catch (e) { debugPrint('AppState Error: _loadTimeAndHabitsData: $e'); }
    try { await _loadPhase14PlusData(); } catch (e) { debugPrint('AppState Error: _loadPhase14PlusData: $e'); }
    
    try {
      _totalEventCount = await _db.getTotalEventCount();
    } catch (e) {
      debugPrint('AppState Error: getTotalEventCount: $e');
      _totalEventCount = 0;
    }

    // Schedule notifications based on loaded data
    final notifSvc = NotificationService();
    await notifSvc.scheduleBillReminders(_billReminders);
    await notifSvc.scheduleHabitReminder(
      id: 2000,
      habitName: _habits.isNotEmpty
          ? _habits.map((h) => h.name).take(3).join(', ')
          : 'your habits',
      hour: 8,
      minute: 0,
    );

    // Auto-post any due recurring transactions (salary, subscriptions, loan EMIs)
    // reuse existing 'prefs' declared above when loading theme/preferences
    final deviceId = prefs.getString('device_id') ?? 'default_device';
    await RecurringEngineService(
      _db,
      notifSvc,
    ).processPendingTransactions(deviceId: deviceId);

    // Request notification permissions on startup (Android 13+)
    await PermissionService.requestNotifications(null);

    _isLoading = false;
    notifyListeners();
  }

  /// Change selected date
  Future<void> setSelectedDate(DateTime date) async {
    final monthChanged =
        date.month != _selectedDate.month || date.year != _selectedDate.year;
    _selectedDate = date;
    await _loadDayData();
    if (monthChanged) {
      await _loadMonthData();
    }
    await _loadHealthData();
    await _loadMindData();
    await _loadTimeAndHabitsData();
    notifyListeners();
  }

  /// Navigate to next/previous day
  Future<void> goToNextDay() async =>
      setSelectedDate(_selectedDate.add(const Duration(days: 1)));
  Future<void> goToPreviousDay() async =>
      setSelectedDate(_selectedDate.subtract(const Duration(days: 1)));

  /// Navigate to next/previous month
  Future<void> goToNextMonth() async {
    _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1, 1);
    await _loadDayData();
    await _loadMonthData();
    notifyListeners();
  }

  Future<void> goToPreviousMonth() async {
    _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1, 1);
    await _loadDayData();
    await _loadMonthData();
    notifyListeners();
  }

  /// Set nav tab
  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  /// Change Global Theme
  Future<void> setThemePreset(
    String preset, [
    Map<String, int>? customColors,
  ]) async {
    _currentThemePreset = preset;
    if (preset == 'custom' && customColors != null) {
      _customThemeColors = customColors;
      AnalysisColors.applyCustomTheme(customColors);
      await SecureStorageService.instance.saveCustomThemeColors(customColors);
    } else {
      _customThemeColors = {};
      AnalysisColors.applyPreset(preset);
    }
    if (_oledMode) AnalysisColors.applyOledOverride();
    await SecureStorageService.instance.saveThemePreset(preset);
    notifyListeners();
  }

  /// Toggle OLED pure-black mode
  Future<void> setOledMode(bool enabled) async {
    _oledMode = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('oled_mode', enabled);
    // Re-apply current theme, then overlay OLED if needed
    if (_currentThemePreset == 'custom') {
      AnalysisColors.applyCustomTheme(_customThemeColors);
    } else {
      AnalysisColors.applyPreset(_currentThemePreset);
    }
    if (enabled) AnalysisColors.applyOledOverride();
    notifyListeners();
  }

  /// Change font preset
  Future<void> setFont(String fontKey) async {
    _selectedFont = fontKey;
    AppTheme.selectedFont =
        fontKey; // sync static field so darkTheme getter picks it up
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_font', fontKey);
    notifyListeners();
  }

  /// Enable/disable scheduled auto-theme
  Future<void> setScheduleEnabled(bool enabled) async {
    _scheduleEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('schedule_enabled', enabled);
    notifyListeners();
  }

  /// Add a schedule rule
  Future<void> addScheduleRule(Map<String, dynamic> rule) async {
    if (_scheduleRules.length >= 4) return; // max 4 rules
    _scheduleRules = [..._scheduleRules, rule];
    await _saveScheduleRules();
    notifyListeners();
  }

  /// Remove a schedule rule by index
  Future<void> removeScheduleRule(int index) async {
    _scheduleRules = [..._scheduleRules]..removeAt(index);
    await _saveScheduleRules();
    notifyListeners();
  }

  Future<void> _saveScheduleRules() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('schedule_rules', jsonEncode(_scheduleRules));
  }

  /// Export current theme state as a compact base64 code
  String exportThemeCode() {
    final data = {
      'preset': _currentThemePreset,
      'font': _selectedFont,
      'oled': _oledMode,
      if (_currentThemePreset == 'custom') 'colors': _customThemeColors,
    };
    return base64Url.encode(utf8.encode(jsonEncode(data)));
  }

  /// Import and apply a theme code. Returns true on success.
  Future<bool> importThemeCode(String code) async {
    try {
      final decoded =
          jsonDecode(utf8.decode(base64Url.decode(code)))
              as Map<String, dynamic>;
      final preset = decoded['preset'] as String? ?? 'midnight';
      final font = decoded['font'] as String? ?? 'inter';
      final oled = decoded['oled'] as bool? ?? false;
      Map<String, int>? customColors;
      if (preset == 'custom' && decoded['colors'] != null) {
        customColors = (decoded['colors'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, v as int),
        );
      }
      await setThemePreset(preset, customColors);
      await setFont(font);
      await setOledMode(oled);
      return true;
    } catch (_) {
      return false;
    }
  }

  void togglePerformanceOverlay() {
    _showPerformanceOverlay = !_showPerformanceOverlay;
    notifyListeners();
  }

  // ========================
  // GAMIFICATION (STREAKS)
  // ========================

  Future<void> _updateStreaks() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final lastLoginStr = prefs.getString('last_login_date');
    _currentStreak = prefs.getInt('current_streak') ?? 0;
    _bestStreak = prefs.getInt('best_streak') ?? 0;

    if (lastLoginStr != null) {
      final lastLogin = DateTime.parse(lastLoginStr);
      final difference = today
          .difference(DateTime(lastLogin.year, lastLogin.month, lastLogin.day))
          .inDays;

      if (difference == 1) {
        // Logged in yesterday
        _currentStreak++;
      } else if (difference > 1) {
        // Missed a day
        _currentStreak = 1;
      }
    } else {
      // First login!
      _currentStreak = 1;
    }

    if (_currentStreak > _bestStreak) {
      _bestStreak = _currentStreak;
      await prefs.setInt('best_streak', _bestStreak);
    }

    await prefs.setInt('current_streak', _currentStreak);
    await prefs.setString('last_login_date', today.toIso8601String());
  }

  // ========================
  // DATA OPERATIONS
  // ========================

  /// Add a new expense event
  Future<void> addExpense({
    required String title,
    required double amount,
    required String category,
    DateTime? date,
    String? notes,
    String? paymentPlatform,
    String? paymentMethod,
    String? forPersonId,
    bool isReimbursable = false,
    String? tripId,
    String? receiptPath,
  }) async {
    final event = LifeEvent.create(
      title: title,
      category: category,
      deviceId: deviceId,
      eventDateTime: date ?? _selectedDate,
      eventType: EventType.expense,
      notes: notes,
      tripId: tripId,
      receiptPath: receiptPath,
    );

    final financial = FinancialDetail(
      id: const Uuid().v4(),
      eventId: event.id,
      amount: amount,
      transactionType: TransactionType.debit,
      paymentPlatform: paymentMethod ?? paymentPlatform,
      forPersonId: forPersonId,
      isReimbursable: isReimbursable,
    );

    await _db.insertEvent(event, financial: financial);

    // Update trip spent if linked
    if (tripId != null) {
      await _db.updateTripSpent(tripId);
      await _loadTrips();
    }

    await _refresh();
  }

  /// Add a new income event
  Future<void> addIncome({
    required String title,
    required double amount,
    required String category,
    DateTime? date,
    String? notes,
    String? fromPersonId,
    String? receiptPath,
    String? paymentMethod,
  }) async {
    final event = LifeEvent.create(
      title: title,
      category: category,
      deviceId: deviceId,
      eventDateTime: date ?? _selectedDate,
      eventType: EventType.income,
      notes: notes,
      receiptPath: receiptPath,
    );

    final financial = FinancialDetail(
      id: const Uuid().v4(),
      eventId: event.id,
      amount: amount,
      transactionType: TransactionType.credit,
      forPersonId: fromPersonId,
      paymentPlatform: paymentMethod,
    );

    await _db.insertEvent(event, financial: financial);
    await _refresh();
  }

  /// Add a journal/general event
  Future<void> addJournalEntry({
    required String title,
    required String category,
    DateTime? date,
    String? description,
    String? notes,
    int? moodScore,
    String? moodEmoji,
  }) async {
    final event = LifeEvent.create(
      title: title,
      category: category,
      deviceId: deviceId,
      eventDateTime: date ?? _selectedDate,
      eventType: EventType.journal,
      description: description,
      notes: notes,
      moodScore: moodScore,
      moodEmoji: moodEmoji,
    );

    await _db.insertEvent(event);
    await _refresh();
  }

  /// Add a generic LifeEvent
  Future<void> addEvent(LifeEvent event) async {
    await _db.insertEvent(event, financial: event.financialDetail);
    await _refresh();
  }

  /// Update an existing event and optional financial detail.
  Future<void> updateEventWithFinancial(
    LifeEvent event, {
    FinancialDetail? financialDetail,
  }) async {
    final existing = await _db.getEventById(event.id);
    final oldTripId = existing?.tripId;

    await _db.updateEvent(event);
    if (financialDetail != null) {
      await _db.updateFinancialDetail(financialDetail);
    }

    // Recompute affected trips when trip association changed.
    if (oldTripId != null) {
      await _db.updateTripSpent(oldTripId);
    }
    if (event.tripId != null && event.tripId != oldTripId) {
      await _db.updateTripSpent(event.tripId!);
    }
    if (oldTripId != null || event.tripId != null) {
      await _loadTrips();
    }

    await _refresh();
  }

  Future<LifeEvent?> getEventById(String eventId) async {
    return _db.getEventById(eventId);
  }

  /// Delete an event (soft delete)
  Future<void> deleteEvent(String eventId) async {
    // 1. Get event to check for tripId
    final event = await _db.getEventById(eventId);
    final tripId = event?.tripId;

    // 2. Perform soft delete
    await _db.softDeleteEvent(eventId);

    // 3. Recalculate trip total if necessary
    if (tripId != null) {
      await _db.updateTripSpent(tripId);
      await _loadTrips(); // Refresh cached trips
    }

    await _refresh();
  }

  /// Search events
  Future<List<LifeEvent>> searchEvents(String query) async {
    return _db.searchEvents(query);
  }

  Future<List<LifeEvent>> getEventsForDay(DateTime date) async {
    return await _db.getEventsForDay(date);
  }

  /// Add a person
  Future<void> addPerson(
    String name, {
    String? relationship,
    String? phone,
    String? notes,
  }) async {
    final person = Person(
      id: const Uuid().v4(),
      name: name,
      relationship: relationship,
      phone: phone,
      notes: notes,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _db.insertPerson(person);
    await _loadPersons();
    notifyListeners();
  }

  Future<List<Person>> getPersons() async {
    return await _db.getPersons();
  }

  Future<List<Map<String, dynamic>>> getDebts() async {
    return await _db.getDebts();
  }

  Future<void> settleDebt(String personId, {bool recordIncome = false}) async {
    await _db.settleDebt(
      personId,
      recordIncome: recordIncome,
      deviceId: deviceId,
    );
    await _refresh();
  }

  Future<void> settleEventDebt(
    String eventId, {
    bool recordIncome = false,
  }) async {
    await _db.settleEventDebt(eventId, recordIncome: recordIncome);
    await _refresh();
  }

  Future<List<SplitTransaction>> getSplitsForEvent(String eventId) async {
    return await _db.getSplitsForEvent(eventId);
  }

  Future<void> clearUnsettledSplitsForEvent(String eventId) async {
    await _db.clearUnsettledSplitsForEvent(eventId);
  }

  Future<List<Map<String, dynamic>>> getFullSplitLedger(String eventId) async {
    return await _db.getFullSplitLedger(eventId);
  }

  Future<bool> unsplitEvent(String eventId) async {
    final result = await _db.unsplitEvent(eventId);
    if (result) await _refresh();
    return result;
  }

  Future<void> updateEventTags(String eventId, List<String> tags) async {
    await _db.updateEventTags(eventId, tags);
    await _refresh();
  }

  Future<void> toggleEventFlag(String eventId, bool flagged) async {
    await _db.toggleEventFlag(eventId, flagged);
    await _refresh();
  }

  Future<void> deletePerson(String personId) async {
    await _db.deletePerson(personId);
    await _loadPersons();
    notifyListeners();
  }

  Future<void> updateReceiptPath(String eventId, String? path) async {
    await _db.updateReceiptPath(eventId, path);
  }

  Future<String?> getReceiptPath(String eventId) async {
    return await _db.getReceiptPath(eventId);
  }

  Future<List<Map<String, dynamic>>> getMoodSpendingStats() async {
    return await _db.getMoodSpendingStats();
  }

  // ========================
  // EXPORT / IMPORT
  // ========================

  Future<String> exportToCsv() async {
    final rows = await _db.getAllEventsForExport();
    final buffer = StringBuffer();
    buffer.writeln(
      'Date,Title,Category,Type,Amount,Transaction,Platform,Notes',
    );
    for (final row in rows) {
      final ms = row['event_datetime'] as int;
      final date = DateTime.fromMillisecondsSinceEpoch(ms);
      final dateStr =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      String esc(dynamic v) {
        if (v == null) return '';
        final s = v.toString().replaceAll('"', "'");
        return '"$s"';
      }

      buffer.writeln(
        '${esc(dateStr)},${esc(row['title'])},${esc(row['category'])},${esc(row['event_type'])},'
        '${esc(row['amount'])},${esc(row['transaction_type'])},${esc(row['payment_platform'])},${esc(row['notes'])}',
      );
    }
    return buffer.toString();
  }

  /// Export all data
  Future<Map<String, dynamic>> exportData() async {
    return _db.exportAllData();
  }

  /// Import data from file picker
  Future<bool> importDataFromFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result == null || result.files.isEmpty) return false;

      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;
      await _db.importAllData(data);
      await _refresh();
      await _loadTrips();
      return true;
    } catch (e) {
      debugPrint('Import error: $e');
      return false;
    }
  }

  /// Import data from map
  Future<void> importData(Map<String, dynamic> data) async {
    await _db.importAllData(data);
    await _refresh();
  }

  // ========================
  // PRIVATE HELPERS
  // ========================

  Future<void> _loadDayData() async {
    _todayEvents = await _db.getEventsForDay(_selectedDate);
  }

  Future<void> _loadMonthData() async {
    _monthEvents = await _db.getEventsForMonth(
      _selectedDate.year,
      _selectedDate.month,
    );
    _monthlySummary = await _db.getMonthlySummary(
      _selectedDate.year,
      _selectedDate.month,
    );
    _categoryBreakdown = await _db.getCategoryBreakdown(
      _selectedDate.year,
      _selectedDate.month,
    );
    _monthlySpentByCategory = await _db.getMonthlySpentByCategory(
      _selectedDate.year,
      _selectedDate.month,
    );
  }

  Future<void> _loadPersons() async {
    _persons = await _db.getPersons();
    notifyListeners();
  }

  // Public wrapper for DebtScreen
  Future<void> loadPersons() async {
    await _loadPersons();
  }

  Future<void> _loadAccounts() async {
    _accounts = await _db.getAccounts();
  }

  Future<void> _loadTrips() async {
    _trips = await _db.getTrips();
  }

  Future<void> _loadBudgets() async {
    _budgets = await _db.getBudgets();
  }

  /// Public: reload custom categories into CategoryConstants (called after saving new category)
  Future<void> loadCustomCategories() async {
    final data = await _db.getCustomCategories();
    await CategoryConstants.loadCustomCategories(data);
    notifyListeners();
  }

  Future<void> _loadSavingsGoals() async {
    _savingsGoals = await _db.getSavingsGoals();
  }

  Future<void> _loadLast6Months() async {
    _last6MonthsSummary = await _db.getLast6MonthsSummary();
  }

  Future<void> _loadAllEvents() async {
    _allEvents = await _db.getAllEvents();
  }

  /// Public wrapper for refreshing all cached data — used after external DB operations.
  Future<void> refreshData() async => await _refresh();

  Future<void> _refresh() async {
    await _loadDayData();
    await _loadMonthData();
    await _loadAllEvents();
    await _loadBudgets();
    await _loadSavingsGoals();
    await _loadLast6Months();
    await _loadInvestments();
    await _loadBillReminders();
    await _loadDailySpending();
    await _loadAIModels();
    await _loadHealthData();
    await _loadMindData();
    _totalEventCount = await _db.getTotalEventCount();
    notifyListeners();
  }

  Future<void> _loadAIModels() async {
    _aiModels = await _db.getAIModels();
  }

  // ========================
  // INVESTMENTS
  // ========================

  Future<void> _loadInvestments() async {
    _investments = await _db.getInvestments();
  }

  Future<void> addInvestment(Investment investment) async {
    await _db.insertInvestment(investment);
    await _loadInvestments();
    notifyListeners();
  }

  Future<void> updateInvestment(Investment investment) async {
    await _db.updateInvestment(investment);
    await _loadInvestments();
    notifyListeners();
  }

  Future<void> deleteInvestment(String id) async {
    await _db.deleteInvestment(id);
    await _loadInvestments();
    notifyListeners();
  }

  // ========================
  // BUDGET OPERATIONS
  // ========================

  Future<void> saveBudget({
    String? id,
    required String category,
    required double amount,
  }) async {
    final budgetId = id ?? const Uuid().v4();
    await _db.upsertBudget(budgetId, category, amount);
    await _loadBudgets();
    notifyListeners();
  }

  Future<void> deleteBudget(String id) async {
    await _db.deleteBudget(id);
    await _loadBudgets();
    notifyListeners();
  }

  // ========================
  // SAVINGS GOALS OPERATIONS
  // ========================

  Future<void> saveSavingsGoal({
    String? id,
    required String name,
    required double targetAmount,
    required double currentAmount,
    DateTime? targetDate,
    String? color,
    String? icon,
  }) async {
    await _db.upsertSavingsGoal(
      id: id ?? const Uuid().v4(),
      name: name,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      targetDate: targetDate,
      color: color,
      icon: icon,
    );
    await _loadSavingsGoals();
    notifyListeners();
  }

  Future<void> deleteSavingsGoal(String id) async {
    await _db.deleteSavingsGoal(id);
    await _loadSavingsGoals();
    notifyListeners();
  }

  Future<void> updateGoalAmount(String id, double amount) async {
    await _db.updateGoalAmount(id, amount);
    await _loadSavingsGoals();
    notifyListeners();
  }

  // ========================
  // BILL REMINDERS
  // ========================

  Future<void> _loadBillReminders() async {
    _billReminders = await _db.getBillReminders();
  }

  Future<void> saveBillReminder({
    String? id,
    required String title,
    required double amount,
    required String category,
    required int dueDay,
    String? notes,
  }) async {
    await _db.upsertBillReminder(
      id: id ?? const Uuid().v4(),
      title: title,
      amount: amount,
      category: category,
      dueDay: dueDay,
      notes: notes,
    );
    await _loadBillReminders();
    // Reschedule bill notifications whenever bills change
    await NotificationService().scheduleBillReminders(_billReminders);
    notifyListeners();
  }

  // ========================
  // TRIP OPERATIONS
  // ========================

  Future<void> saveTrip({
    String? id,
    required String name,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String status = 'planned',
    String? notes,
  }) async {
    await _db.upsertTrip(
      id: id ?? const Uuid().v4(),
      name: name,
      destination: destination,
      startDate: startDate,
      endDate: endDate,
      budget: budget,
      status: status,
      notes: notes,
    );
    await _loadTrips();
    notifyListeners();
  }

  Future<void> deleteTrip(String id) async {
    await _db.deleteTrip(id);
    await _loadTrips();
    notifyListeners();
  }

  Future<List<LifeEvent>> getTripEvents(String tripId) async {
    final data = await _db.getTripEvents(tripId);
    return data.map((e) {
      // Manually construct FinancialDetail if present in joined query
      FinancialDetail? financialDetail;
      if (e['financial_id'] != null) {
        financialDetail = FinancialDetail(
          id: e['financial_id'],
          eventId: e['id'],
          amount: (e['amount'] as num?)?.toDouble() ?? 0,
          transactionType: TransactionType.values.firstWhere(
            (t) => t.toString() == 'TransactionType.${e['transaction_type']}',
            orElse: () => TransactionType.debit,
          ),
          paymentPlatform: e['payment_platform'],
          forPersonId: e['for_person_id'],
          isReimbursable: (e['is_reimbursable'] as int?) == 1,
        );
      }

      return LifeEvent.fromMap(e).copyWith(financialDetail: financialDetail);
    }).toList();
  }

  Future<void> markBillPaid(String id) async {
    await _db.markBillPaid(id);
    await _loadBillReminders();
    // Reschedule - paid bill won't show up in future reminders
    await NotificationService().scheduleBillReminders(_billReminders);
    notifyListeners();
  }

  Future<void> deleteBillReminder(String id) async {
    await _db.deleteBillReminder(id);
    await _loadBillReminders();
    // Cancel removed bill notification
    await NotificationService().scheduleBillReminders(_billReminders);
    notifyListeners();
  }

  // ========================
  // SPENDING HEATMAP
  // ========================

  Future<void> _loadDailySpending() async {
    _dailySpending = await _db.getDailySpendingForMonth(
      _heatmapYear,
      _heatmapMonth,
    );
  }

  Future<void> changeHeatmapMonth(int year, int month) async {
    _heatmapYear = year;
    _heatmapMonth = month;
    await _loadDailySpending();
    notifyListeners();
  }

  // ========================
  // AI MODEL OPERATIONS
  // ========================

  Future<void> saveAIModel({required String name}) async {
    final model = AIModel(
      id: const Uuid().v4(),
      name: name,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _db.insertAIModel(model);
    await _loadAIModels();
    notifyListeners();
  }

  Future<void> deleteAIModel(String id) async {
    await _db.deleteAIModel(id);
    await _loadAIModels();
    notifyListeners();
  }

  // ========================
  // AI RAG CONTEXT EXPORT
  // ========================

  Future<String> extractFinancialContext() async {
    final buffer = StringBuffer();
    buffer.writeln(
      "Current Month Overview (${_selectedDate.year}-${_selectedDate.month}):",
    );
    buffer.writeln("Total Income: $monthlyIncome");
    buffer.writeln("Total Expense: $monthlyExpense");
    buffer.writeln("Top Categories:");
    for (var cat in categoryBreakdown.take(3)) {
      buffer.writeln("- ${cat['category']}: ${cat['total']}");
    }

    // Add Wealth & Net Worth
    buffer.writeln("\nWealth & Net Worth:");
    buffer.writeln("Total Net Worth: $netWorth");
    if (_investments.isNotEmpty) {
      buffer.writeln("Investments:");
      for (var inv in _investments) {
        buffer.writeln(
          "- ${inv.name} (${inv.assetClass}): ${inv.currentValue} (Invested: ${inv.investedAmount})",
        );
      }
    }

    if (_budgets.isNotEmpty) {
      buffer.writeln("\nBudgets:");
      for (var b in _budgets) {
        final cat = b['category'];
        final spentAmt = _monthlySpentByCategory.entries
            .where((e) => e.key == cat || e.key.startsWith('$cat > '))
            .fold(0.0, (s, e) => s + e.value);
        buffer.writeln('- $cat: $spentAmt / ${b['amount']}');
      }
    }

    final debts = await _db.getDebts();
    if (debts.isNotEmpty) {
      buffer.writeln("\nUnpaid Debts:");
      for (var d in debts) {
        buffer.writeln("- ${d['person_name']}: ${d['total_owed']}");
      }
    }

    final recent = await _db.searchEvents('');
    buffer.writeln("\nRecent Transactions (Last 20):");
    for (var e in recent.take(20)) {
      buffer.writeln(
        "- ${e.eventDateTime.toIso8601String().split('T')[0]}: ${e.title} (${e.category}) - ${e.financialDetail?.amount}",
      );
    }

    return buffer.toString();
  }

  // ========================
  // PHASE 11: HEALTH, FITNESS & NUTRITION CRUD
  // ========================

  Future<void> _loadHealthData() async {
    final start = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final end = start.add(const Duration(days: 1));

    // Load Metrics
    final metrics = await _db.getHealthMetricsForDateRange(start, end);
    if (metrics.isNotEmpty) {
      _todayHealthMetric = metrics.first;
    } else {
      // If we don't have today's metric, see if we can get the latest to show previous weight
      final latest = await _db.getLatestHealthMetric();
      if (latest != null) {
        _todayHealthMetric = HealthMetric(
          id: const Uuid().v4(),
          date: start,
          weight: latest.weight,
          bodyFat: latest.bodyFat,
          waterIntake: 0,
        );
      } else {
        _todayHealthMetric = null;
      }
    }

    // Load Fitness & Nutrition
    _todayFitnessLogs = await _db.getFitnessLogsForDateRange(start, end);
    _todayNutritionLogs = await _db.getNutritionLogsForDate(_selectedDate);
  }

  Future<void> saveHealthMetric({
    double? weight,
    double? bodyFat,
    int? waterIntake,
  }) async {
    final start = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final metricId = _todayHealthMetric?.id ?? const Uuid().v4();

    final metric = HealthMetric(
      id: metricId,
      date: start,
      weight: weight ?? _todayHealthMetric?.weight,
      bodyFat: bodyFat ?? _todayHealthMetric?.bodyFat,
      waterIntake: waterIntake ?? _todayHealthMetric?.waterIntake ?? 0,
    );

    await _db.insertHealthMetric(metric);
    await _loadHealthData();
    notifyListeners();
  }

  Future<void> addWaterIntake(int amountMl) async {
    final currentWater = _todayHealthMetric?.waterIntake ?? 0;
    await saveHealthMetric(waterIntake: currentWater + amountMl);
  }

  Future<void> removeWaterIntake(int amountMl) async {
    final currentWater = _todayHealthMetric?.waterIntake ?? 0;
    final newAmount = (currentWater - amountMl).clamp(0, 99999);
    await saveHealthMetric(waterIntake: newAmount);
  }

  Future<void> setWaterIntake(int amountMl) async {
    await saveHealthMetric(waterIntake: amountMl.clamp(0, 99999));
  }

  Future<void> saveFitnessLog(FitnessLog log) async {
    await _db.insertFitnessLog(log);
    await _loadHealthData();
    notifyListeners();
  }

  Future<void> deleteFitnessLog(String id) async {
    await _db.deleteFitnessLog(id);
    await _loadHealthData();
    notifyListeners();
  }

  Future<void> saveNutritionLog(NutritionLog log) async {
    await _db.insertNutritionLog(log);
    await _loadHealthData();
    notifyListeners();
  }

  Future<void> deleteNutritionLog(String id) async {
    await _db.deleteNutritionLog(id);
    await _loadHealthData();
    notifyListeners();
  }

  // ========================
  // PHASE 12: SLEEP, MIND & EMOTIONAL WELL-BEING
  // ========================

  Future<void> _loadMindData() async {
    final start = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final end = start.add(const Duration(days: 1));

    // Load Sleep Log for selected date
    final sleepLogs = await _db.getSleepLogsForDateRange(start, end);
    _todaySleepLog = sleepLogs.isNotEmpty ? sleepLogs.first : null;

    // Load other metrics
    _todayMoodEntries = await _db.getMoodEntriesForDateRange(start, end);
    _todayJournalEntries = await _db.getJournalEntriesForDate(_selectedDate);
    _todayMindfulnessLogs = await _db.getMindfulnessLogsForDate(_selectedDate);
    _todayCaffeineLogs = await _db.getCaffeineLogsForDate(_selectedDate);
    _todayEnergyLogs = await _db.getEnergyLogsForDate(_selectedDate);
  }

  // Sleep
  Future<void> saveSleepLog(SleepLog log) async {
    await _db.insertSleepLog(log);
    await _loadMindData();
    notifyListeners();
  }

  Future<void> deleteSleepLog(String id) async {
    await _db.deleteSleepLog(id);
    await _loadMindData();
    notifyListeners();
  }

  // Mood
  Future<void> saveMoodEntry(MoodEntry entry) async {
    await _db.insertMoodEntry(entry);
    await _loadMindData();
    notifyListeners();
  }

  Future<void> deleteMoodEntry(String id) async {
    await _db.deleteMoodEntry(id);
    await _loadMindData();
    notifyListeners();
  }

  // Journal
  Future<void> saveJournalEntry(JournalEntry entry) async {
    await _db.insertJournalEntry(entry);
    await _loadMindData();
    notifyListeners();
  }

  Future<void> deleteJournalEntry(String id) async {
    await _db.deleteJournalEntry(id);
    await _loadMindData();
    notifyListeners();
  }

  // Mindfulness
  Future<void> saveMindfulnessLog(MindfulnessLog log) async {
    await _db.insertMindfulnessLog(log);
    await _loadMindData();
    notifyListeners();
  }

  Future<void> deleteMindfulnessLog(String id) async {
    await _db.deleteMindfulnessLog(id);
    await _loadMindData();
    notifyListeners();
  }

  // Caffeine
  Future<void> saveCaffeineLog(CaffeineLog log) async {
    await _db.insertCaffeineLog(log);
    await _loadMindData();
    notifyListeners();
  }

  Future<void> deleteCaffeineLog(String id) async {
    await _db.deleteCaffeineLog(id);
    await _loadMindData();
    notifyListeners();
  }

  // Energy
  Future<void> saveEnergyLog(EnergyLog log) async {
    await _db.insertEnergyLog(log);
    await _loadMindData();
    notifyListeners();
  }

  Future<void> deleteEnergyLog(String id) async {
    await _db.deleteEnergyLog(id);
    await _loadMindData();
    notifyListeners();
  }

  // ========================
  // PHASE 13: TIME, PRODUCTIVITY & HABITS
  // ========================

  Future<void> _loadTimeAndHabitsData() async {
    final start = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final end = start.add(const Duration(days: 1));

    _todayTimeLogs = await _db.getTimeLogsForDate(_selectedDate);
    _habits = await _db.getAllHabits();
    _todayHabitCompletions = await _db.getHabitCompletionsForDateRange(
      start,
      end,
    );
    _visionBoardItems = await _db.getAllVisionBoardItems();
  }

  // Time Logs
  Future<void> saveTimeLog(TimeLog log) async {
    await _db.insertTimeLog(log);
    await _loadTimeAndHabitsData();
    notifyListeners();
  }

  Future<void> deleteTimeLog(String id) async {
    await _db.deleteTimeLog(id);
    await _loadTimeAndHabitsData();
    notifyListeners();
  }

  // Habits
  Future<void> saveHabit(Habit habit) async {
    await _db.insertHabit(habit);
    await _loadTimeAndHabitsData();
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    await _db.deleteHabit(id);
    await _loadTimeAndHabitsData();
    notifyListeners();
  }

  // Habit Completions
  Future<void> toggleHabitCompletion(String habitId, DateTime date) async {
    final isCompleted = _todayHabitCompletions.any((c) => c.habitId == habitId);
    if (isCompleted) {
      await _db.deleteHabitCompletion(habitId, date);
    } else {
      final completion = HabitCompletion(
        id: const Uuid().v4(),
        habitId: habitId,
        date: date,
      );
      await _db.insertHabitCompletion(completion);
    }
    await _loadTimeAndHabitsData();
    notifyListeners();
  }

  // Vision Board Items
  Future<void> saveVisionBoardItem(VisionBoardItem item) async {
    await _db.insertVisionBoardItem(item);
    await _loadTimeAndHabitsData();
    notifyListeners();
  }

  Future<void> deleteVisionBoardItem(String id) async {
    await _db.deleteVisionBoardItem(id);
    await _loadTimeAndHabitsData();
    notifyListeners();
  }

  // ========================
  // PHASE 14+ SHARED LOAD
  // ========================
  Future<void> _loadPhase14PlusData() async {
    _learningLogs = await _db.getAllLearningLogs();
    _careerEvents = await _db.getAllCareerEvents();
    _homeTasks = await _db.getAllHomeTasks();
    _vehicleLogs = await _db.getAllVehicleLogs();
    _vaultDocuments = await _db.getAllVaultDocuments();
    _giftLogs = await _db.getAllGiftLogs();
    _wishlistItems = await _db.getAllWishlistItems();
    _returnTrackers = await _db.getAllReturnTrackers();
  }

  // Phase 14A: Learning
  Future<void> saveLearningLog(LearningLog log) async {
    await _db.insertLearningLog(log);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> deleteLearningLog(String id) async {
    await _db.deleteLearningLog(id);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  // Phase 14A: Career
  Future<void> saveCareerEvent(CareerEvent e) async {
    await _db.insertCareerEvent(e);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> deleteCareerEvent(String id) async {
    await _db.deleteCareerEvent(id);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  // Phase 14A: Home Tasks
  Future<void> saveHomeTask(HomeTask t) async {
    await _db.insertHomeTask(t);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> deleteHomeTask(String id) async {
    await _db.deleteHomeTask(id);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> toggleHomeTask(HomeTask t) async {
    final updated = HomeTask(
      id: t.id,
      title: t.title,
      category: t.category,
      dueDate: t.dueDate,
      isCompleted: !t.isCompleted,
      notes: t.notes,
    );
    await _db.updateHomeTask(updated);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  // Phase 14A: Vehicle Logs
  Future<void> saveVehicleLog(VehicleLog log) async {
    await _db.insertVehicleLog(log);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> deleteVehicleLog(String id) async {
    await _db.deleteVehicleLog(id);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  // Phase 14B: Packing Items (trip-scoped, loaded on demand)
  Future<List<PackingItem>> getPackingItemsForTrip(String tripId) async =>
      _db.getPackingItemsForTrip(tripId);
  Future<void> savePackingItem(PackingItem item) async {
    await _db.insertPackingItem(item);
    notifyListeners();
  }

  Future<void> deletePackingItem(String id) async {
    await _db.deletePackingItem(id);
    notifyListeners();
  }

  Future<void> togglePackingItem(PackingItem item) async {
    final updated = PackingItem(
      id: item.id,
      tripId: item.tripId,
      name: item.name,
      category: item.category,
      isPacked: !item.isPacked,
    );
    await _db.updatePackingItem(updated);
    notifyListeners();
  }

  // Phase 14B: Forex
  Future<void> saveForexRate(ForexRate r) async {
    await _db.insertForexRate(r);
    _forexRates = await _db.getAllForexRates();
    notifyListeners();
  }

  // Phase 14B: Trip Days
  Future<List<TripDay>> getTripDaysForTrip(String tripId) async =>
      _db.getTripDaysForTrip(tripId);
  Future<void> saveTripDay(TripDay d) async {
    await _db.insertTripDay(d);
    notifyListeners();
  }

  Future<void> deleteTripDay(String id) async {
    await _db.deleteTripDay(id);
    notifyListeners();
  }

  // Phase 15: Vault
  Future<void> saveVaultDocument(VaultDocument doc) async {
    await _db.insertVaultDocument(doc);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> deleteVaultDocument(String id) async {
    await _db.deleteVaultDocument(id);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  // Phase 15: Gift Logs
  Future<void> saveGiftLog(GiftLog log) async {
    await _db.insertGiftLog(log);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> deleteGiftLog(String id) async {
    await _db.deleteGiftLog(id);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  // Phase 16: Wishlist
  Future<void> saveWishlistItem(WishlistItem item) async {
    await _db.insertWishlistItem(item);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> deleteWishlistItem(String id) async {
    await _db.deleteWishlistItem(id);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> toggleWishlistPurchased(WishlistItem item) async {
    final updated = WishlistItem(
      id: item.id,
      name: item.name,
      url: item.url,
      targetPrice: item.targetPrice,
      notes: item.notes,
      isPurchased: !item.isPurchased,
    );
    await _db.updateWishlistItem(updated);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  // Phase 16: Return Tracker
  Future<void> saveReturnTracker(ReturnTracker t) async {
    await _db.insertReturnTracker(t);
    await _loadPhase14PlusData();
    notifyListeners();
  }

  Future<void> deleteReturnTracker(String id) async {
    await _db.deleteReturnTracker(id);
    await _loadPhase14PlusData();
    notifyListeners();
  }
}
