import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import 'package:life_ledger/core/utils/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/constants/category_constants.dart';
import '../../../core/components/premium_button.dart';
import '../../../core/components/custom_numpad.dart';
import '../../../core/services/ocr_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../core/utils/haptic_system.dart';
import '../../../core/utils/formatting_utils.dart';
import '../../../core/components/glass_card.dart';

class AddEventScreen extends StatefulWidget {
  final DateTime? initialDate;
  final String? initialTripId;

  const AddEventScreen({super.key, this.initialDate, this.initialTripId});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen>
    with SingleTickerProviderStateMixin {
  // State
  bool _isExpense = true;
  String _amountStr = '0';
  String _selectedCategory = '';
  DateTime _selectedDate = DateTime.now();
  String? _selectedTripId;
  String _note = '';
  String? _receiptPath;
  bool _isSaving = false;
  String _title = '';
  String _paymentMethod = 'UPI'; // default

  // Auto-categorize suggestion
  String? _suggestedCategory;

  // Animation
  late AnimationController _animationController;

  // Controllers
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  // Payment method options
  static const List<Map<String, dynamic>> _paymentMethods = [
    {'label': 'Cash', 'icon': Icons.money_rounded},
    {'label': 'UPI', 'icon': Icons.qr_code_rounded},
    {'label': 'Card', 'icon': Icons.credit_card_rounded},
    {'label': 'Bank', 'icon': Icons.account_balance_rounded},
    {'label': 'EMI', 'icon': Icons.calendar_month_rounded},
  ];

  static const List<double> _expenseQuickAdds = [100, 500, 1000, 2000];
  static const List<double> _incomeQuickAdds = [1000, 5000, 10000, 25000];

  // Auto-categorize map
  static const Map<String, String> _autoCategories = {
    'swiggy': 'Food > Delivery',
    'zomato': 'Food > Delivery',
    'uber': 'Transport',
    'ola': 'Transport',
    'rapido': 'Transport',
    'petrol': 'Vehicle > Fuel',
    'cng': 'Vehicle > Fuel',
    'diesel': 'Vehicle > Fuel',
    'salary': 'Finance > Income',
    'amazon': 'Shopping > Electronics',
    'flipkart': 'Shopping',
    'netflix': 'Entertainment',
    'hotstar': 'Entertainment',
    'prime': 'Entertainment',
    'gym': 'Personal Care',
    'electricity': 'Bills & Recharge',
    'recharge': 'Bills & Recharge > Mobile Recharge',
    'wifi': 'Bills & Recharge > Internet Bill',
    'internet': 'Bills & Recharge > Internet Bill',
    'medical': 'Personal Care',
    'medicine': 'Personal Care',
    'grocery': 'Food > Grocery',
    'instamart': 'Food > Grocery',
    'blinkit': 'Food > Grocery',
    'tea': 'Food > Beverages',
    'coffee': 'Food > Beverages',
    'lunch': 'Food > Restaurant',
    'dinner': 'Food > Restaurant',
    'movie': 'Entertainment > Movies',
    'irctc': 'Transport > Train',
    'train': 'Transport > Train',
    'bus': 'Transport > Bus',
  };

  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) _selectedDate = widget.initialDate!;
    _selectedTripId = widget.initialTripId;

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _animationController.forward();

    _titleCtrl.addListener(_onTitleChanged);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _onTitleChanged() {
    final val = _titleCtrl.text.trim().toLowerCase();
    setState(() => _title = _titleCtrl.text.trim());
    if (val.isEmpty) {
      setState(() => _suggestedCategory = null);
      return;
    }
    // Check auto-categorize
    for (final entry in _autoCategories.entries) {
      if (val.contains(entry.key)) {
        if (_selectedCategory.isEmpty) {
          setState(() => _suggestedCategory = entry.value);
        }
        return;
      }
    }
    setState(() => _suggestedCategory = null);
  }

  void _onNumpadKey(String value) {
    if (_amountStr.length > 9) return;
    if (value == '.' && _amountStr.contains('.')) return;
    setState(() {
      HapticSystem.lightTap();
      if (_amountStr == '0' && value != '.') {
        _amountStr = value;
      } else {
        _amountStr += value;
      }
    });
  }

  void _onBackspace() {
    setState(() {
      HapticSystem.lightTap();
      if (_amountStr.length > 1) {
        _amountStr = _amountStr.substring(0, _amountStr.length - 1);
      } else {
        _amountStr = '0';
      }
    });
  }

  void _onClear() {
    HapticSystem.mediumConfirm();
    setState(() => _amountStr = '0');
  }

  void _addToAmount(double value) {
    final current = double.tryParse(_amountStr) ?? 0;
    final next = current + value;
    setState(() {
      HapticSystem.lightTap();
      _amountStr = next == next.roundToDouble()
          ? next.toStringAsFixed(0)
          : next.toStringAsFixed(2);
    });
  }

  Color get _activeColor =>
      _isExpense ? AnalysisColors.expense : AnalysisColors.income;
  bool get _hasValidAmount => (double.tryParse(_amountStr) ?? 0) > 0;
  bool get _canSubmit =>
      _hasValidAmount && _selectedCategory.isNotEmpty && !_isSaving;
  String? get _saveHint {
    if (_hasValidAmount && _selectedCategory.isNotEmpty) {
      return null;
    }
    if (!_hasValidAmount) {
      return 'Enter an amount to continue';
    }
    return 'Select a category to continue';
  }

  bool _isCompactLayout(BuildContext context) =>
      MediaQuery.of(context).size.height <= 760;

  // ───────────────────────────────────────────────
  // BUILD
  // ───────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final saveHint = _saveHint;
    final isCompact = _isCompactLayout(context);

    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      bottomNavigationBar: _buildBottomAction(isCompact),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _activeColor.withValues(alpha: 0.05),
              AnalysisColors.layer0,
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: isCompact ? 4 : 8),
              _buildToggle(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    vertical: isCompact ? SpacingTokens.p2 : SpacingTokens.p4,
                  ),
                  child: Column(
                    children: [
                      Animate(child: _buildAmountCard(compact: isCompact))
                          .fadeIn(duration: 400.ms, delay: 100.ms)
                          .slideY(begin: 0.05, end: 0),
                      
                      Animate(child: _buildBudgetMeter(compact: isCompact))
                          .fadeIn(duration: 400.ms, delay: 200.ms),

                      SizedBox(height: isCompact ? 12 : 20),
                      
                      Animate(child: _buildQuickActionPanel(compact: isCompact))
                          .fadeIn(duration: 400.ms, delay: 300.ms)
                          .slideY(begin: 0.05, end: 0),

                      Animate(child: _buildFinanceInsight(compact: isCompact))
                          .fadeIn(duration: 400.ms, delay: 400.ms),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? SpacingTokens.p3 : SpacingTokens.p4,
                ),
                child: CustomNumpad(
                  onKeyPressed: _onNumpadKey,
                  onBackspace: _onBackspace,
                  onClear: _onClear,
                  compact: isCompact,
                ),
              ),
              SizedBox(height: isCompact ? SpacingTokens.p1 : SpacingTokens.p2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomAction(bool isCompact) {
    final saveHint = _saveHint;
    return SafeArea(
      top: false,
      minimum: EdgeInsets.fromLTRB(
        isCompact ? SpacingTokens.p3 : SpacingTokens.p4,
        isCompact ? SpacingTokens.p1 : SpacingTokens.p2,
        isCompact ? SpacingTokens.p3 : SpacingTokens.p4,
        isCompact ? SpacingTokens.p1 : SpacingTokens.p3,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (saveHint != null)
            Padding(
              padding: EdgeInsets.only(
                bottom: isCompact ? SpacingTokens.p1 : SpacingTokens.p2,
              ),
              child: Text(
                saveHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AnalysisColors.textTertiary,
                  fontSize: isCompact ? 11 : 12,
                ),
              ),
            ),
          PremiumButton(
            label: _isExpense ? 'Save Expense' : 'Save Income',
            variant: ButtonVariant.primary,
            onTap: _canSubmit ? _validateAndSave : null,
            isLoading: _isSaving,
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────
  // HEADER
  // ───────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        SpacingTokens.p2,
        SpacingTokens.p2,
        SpacingTokens.p4,
        0,
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.close, color: AnalysisColors.textSecondary),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: TextField(
              controller: _titleCtrl,
              style: TextStyle(
                color: AnalysisColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: _isExpense
                    ? 'What did you spend on?'
                    : 'What\'s the income source?',
                hintStyle: TextStyle(
                  color: AnalysisColors.textTertiary,
                  fontSize: 14,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
              ),
            ),
          ),
          // Auto-suggest category bubble
          if (_suggestedCategory != null && _selectedCategory.isEmpty)
            GestureDetector(
              onTap: () => setState(() {
                _selectedCategory = _suggestedCategory!;
                _suggestedCategory = null;
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AnalysisColors.accentPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AnalysisColors.accentPrimary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 12,
                      color: AnalysisColors.accentPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _suggestedCategory!.split('>').last.trim(),
                      style: TextStyle(
                        color: AnalysisColors.accentPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────
  // TOGGLE
  // ───────────────────────────────────────────────
  Widget _buildToggle() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: SpacingTokens.p6),
      height: 44,
      decoration: BoxDecoration(
        color: AnalysisColors.layer3,
        borderRadius: BorderRadius.circular(SpacingTokens.r4),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: _isExpense
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.5 - SpacingTokens.p6,
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: _activeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(SpacingTokens.r3),
                border: Border.all(color: _activeColor.withValues(alpha: 0.5)),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: _buildToggleItem('Income', !_isExpense)),
              Expanded(child: _buildToggleItem('Expense', _isExpense)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(String label, bool isActive) {
    return GestureDetector(
      onTap: () {
        HapticSystem.lightTap();
        setState(() => _isExpense = label == 'Expense');
      },
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Text(
          label.toUpperCase(),
          style: TextTokens.textTheme.labelLarge?.copyWith(
            color: isActive ? _activeColor : AnalysisColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────
  // AMOUNT
  // ───────────────────────────────────────────────
  Widget _buildAmountCard({bool compact = false}) {
    final amount = double.tryParse(_amountStr) ?? 0;
    final hasAmount = amount > 0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? SpacingTokens.p4 : SpacingTokens.p6,
      ),
      child: GlassCard(
        padding: EdgeInsets.symmetric(
          vertical: compact ? SpacingTokens.p3 : SpacingTokens.p5,
          horizontal: SpacingTokens.p4,
        ),
        backgroundColor: AnalysisColors.layer2.withValues(alpha: 0.6),
        border: Border.all(
          color: hasAmount
              ? _activeColor.withValues(alpha: 0.3)
              : AnalysisColors.borderDefault,
          width: 1.5,
        ),
        child: Column(
          children: [
            Text(
              _isExpense ? 'AMOUNT SPENT' : 'AMOUNT RECEIVED',
              style: TextStyle(
                color: AnalysisColors.textTertiary,
                fontSize: 10,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 10, right: 4),
                  child: Text(
                    '₹',
                    style: TextStyle(
                      color: hasAmount ? _activeColor : AnalysisColors.textSecondary,
                      fontSize: compact ? 24 : 32,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        color: hasAmount ? _activeColor : AnalysisColors.textSecondary,
                        fontSize: compact ? 48 : 56,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                      child: Text(_amountStr),
                    ),
                  ),
                ),
              ],
            ),
            if (hasAmount) ...[
              const SizedBox(height: 4),
              Container(
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: _activeColor.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: _activeColor.withValues(alpha: 0.5),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────
  // LIVE BUDGET METER
  // ───────────────────────────────────────────────
  Widget _buildBudgetMeter({bool compact = false}) {
    if (!_isExpense) return const SizedBox.shrink();
    final amount = double.tryParse(_amountStr) ?? 0;
    if (amount == 0 || _selectedCategory.isEmpty) {
      return const SizedBox.shrink();
    }

    final state = Provider.of<AppState>(context, listen: false);
    final budgets = state.budgets;
    final spentMap = state.monthlySpentByCategory;

    Map<String, dynamic>? matchedBudget;
    for (final b in budgets) {
      final bCat = b['category'] as String;
      if (_selectedCategory == bCat ||
          _selectedCategory.startsWith('$bCat > ') ||
          _selectedCategory.contains(bCat)) {
        matchedBudget = b;
        break;
      }
    }
    if (matchedBudget == null) return const SizedBox.shrink();

    final budgetLimit = (matchedBudget['amount'] as num).toDouble();
    final bCat = matchedBudget['category'] as String;
    double totalSpent = 0;
    for (final e in spentMap.entries) {
      if (e.key == bCat || e.key.startsWith('$bCat > ')) totalSpent += e.value;
    }

    final afterThis = totalSpent + amount;
    final pct = budgetLimit > 0
        ? (afterThis / budgetLimit).clamp(0.0, 1.0)
        : 0.0;
    final barColor = pct < 0.7
        ? const Color(0xFF00C853)
        : pct < 0.9
        ? Colors.amber
        : AnalysisColors.expense;
    final isOver = afterThis > budgetLimit;
    final fmt = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 24,
        compact ? 2 : 4,
        compact ? 16 : 24,
        0,
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(height: 5, color: AnalysisColors.layer3),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 200),
                  widthFactor: pct,
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? 3 : 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isOver
                    ? '⚠️ Over budget by ${AppFormat.smartCurrency(afterThis - budgetLimit)}'
                    : '${AppFormat.smartCurrency(afterThis)} of ${AppFormat.smartCurrency(budgetLimit)} budget',
                style: TextStyle(
                  fontSize: compact ? 9 : 10,
                  color: barColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(pct * 100).toStringAsFixed(0)}%',
                style: TextStyle(fontSize: compact ? 9 : 10, color: barColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinanceInsight({bool compact = false}) {
    final amount = double.tryParse(_amountStr) ?? 0;
    if (amount <= 0) return const SizedBox.shrink();

    final state = Provider.of<AppState>(context, listen: false);
    final incomeNow = state.monthlyIncome;
    final expenseNow = state.monthlyExpense;

    final projectedIncome = _isExpense ? incomeNow : incomeNow + amount;
    final projectedExpense = _isExpense ? expenseNow + amount : expenseNow;
    final projectedSavings = projectedIncome - projectedExpense;
    final netChange = _isExpense ? -amount : amount;

    final isPositive = netChange >= 0;
    final trendColor = isPositive
        ? AnalysisColors.income
        : AnalysisColors.expense;
    final fmt = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 24,
        compact ? 4 : 6,
        compact ? 16 : 24,
        0,
      ),
      child: Container(
        padding: EdgeInsets.all(compact ? 8 : 10),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(compact ? 10 : 12),
          border: Border.all(color: AnalysisColors.borderDefault),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_graph_rounded,
                  size: compact ? 13 : 14,
                  color: trendColor,
                ),
                SizedBox(width: compact ? 4 : 6),
                Text(
                  _isExpense ? 'Expense impact' : 'Income impact',
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w700,
                    color: AnalysisColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${isPositive ? '+' : '-'}${AppFormat.smartCurrency(netChange.abs())}',
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w700,
                    color: trendColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 6 : 8),
            Row(
              children: [
                Expanded(
                  child: _insightMetric(
                    label: 'Month income',
                    value: AppFormat.smartCurrency(projectedIncome),
                    color: AnalysisColors.income,
                    compact: compact,
                  ),
                ),
                SizedBox(width: compact ? 6 : 8),
                Expanded(
                  child: _insightMetric(
                    label: 'Month expense',
                    value: AppFormat.smartCurrency(projectedExpense),
                    color: AnalysisColors.expense,
                    compact: compact,
                  ),
                ),
                SizedBox(width: compact ? 6 : 8),
                Expanded(
                  child: _insightMetric(
                    label: 'Projected savings',
                    value: AppFormat.smartCurrency(projectedSavings),
                    color: projectedSavings >= 0
                        ? AnalysisColors.accentTertiary
                        : AnalysisColors.expense,
                    compact: compact,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _insightMetric({
    required String label,
    required String value,
    required Color color,
    bool compact = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 6 : 7,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(compact ? 8 : 10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 9 : 10,
              color: AnalysisColors.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: compact ? 1 : 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 10 : 11,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionPanel({bool compact = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? SpacingTokens.p4 : SpacingTokens.p6,
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          compact ? 10 : 12,
          compact ? 8 : 10,
          compact ? 10 : 12,
          compact ? 10 : 12,
        ),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(compact ? 12 : 14),
          border: Border.all(color: AnalysisColors.borderDefault),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionLabel('Quick actions', compact: compact),
            SizedBox(height: compact ? 8 : 10),
            _buildDateChips(compact: compact),
            SizedBox(height: compact ? 8 : 10),
            _buildPaymentMethods(compact: compact),
            SizedBox(height: compact ? 8 : 10),
            _buildAmountShortcuts(compact: compact),
            SizedBox(height: compact ? 8 : 10),
            _buildQuickDetails(compact: compact),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text, {bool compact = false}) {
    return Text(
      text.toUpperCase(),
      style: TextTokens.textTheme.labelSmall?.copyWith(
        color: AnalysisColors.textTertiary,
        letterSpacing: compact ? 0.4 : 0.6,
        fontWeight: FontWeight.w700,
        fontSize: compact ? 10 : null,
      ),
    );
  }

  Widget _buildAmountShortcuts({bool compact = false}) {
    final values = _isExpense ? _expenseQuickAdds : _incomeQuickAdds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel('Add amount', compact: compact),
        SizedBox(height: compact ? 6 : 8),
        Wrap(
          spacing: compact ? 6 : 8,
          runSpacing: compact ? 6 : 8,
          children: values.map((value) {
            final label = NumberFormat.compactCurrency(
              locale: 'en_IN',
              symbol: '+₹',
              decimalDigits: 0,
            ).format(value);
            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(compact ? 16 : 18),
                onTap: () {
                  HapticSystem.lightTap();
                  _addToAmount(value);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 10 : 12,
                    vertical: compact ? 7 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: _activeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(compact ? 16 : 18),
                    border: Border.all(
                      color: _activeColor.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: compact ? 11 : 12,
                      color: _activeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────
  // DATE QUICK CHIPS
  // ───────────────────────────────────────────────
  Widget _buildDateChips({bool compact = false}) {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final isToday = _isSameDay(_selectedDate, today);
    final isYesterday = _isSameDay(_selectedDate, yesterday);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel('Date', compact: compact),
        SizedBox(height: compact ? 6 : 8),
        Wrap(
          spacing: compact ? 6 : 8,
          runSpacing: compact ? 6 : 8,
          children: [
            _dateChip('Today', isToday, () {
              setState(() => _selectedDate = today);
            }, compact: compact),
            _dateChip('Yesterday', isYesterday, () {
              setState(() => _selectedDate = yesterday);
            }, compact: compact),
            _dateChip(
              (!isToday && !isYesterday)
                  ? DateFormat('d MMM').format(_selectedDate)
                  : 'Custom',
              !isToday && !isYesterday,
              _showDateSheet,
              compact: compact,
            ),
          ],
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _dateChip(
    String label,
    bool selected,
    VoidCallback onTap, {
    bool compact = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 12,
            vertical: compact ? 7 : 8,
          ),
          decoration: BoxDecoration(
            color: selected
                ? _activeColor.withValues(alpha: 0.12)
                : AnalysisColors.layer3,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? _activeColor.withValues(alpha: 0.4)
                  : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: compact ? 11 : 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? _activeColor : AnalysisColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────
  // PAYMENT METHOD QUICK-SELECT
  // ───────────────────────────────────────────────
  Widget _buildPaymentMethods({bool compact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel('Payment method', compact: compact),
        SizedBox(height: compact ? 6 : 8),
        Wrap(
          spacing: compact ? 6 : 8,
          runSpacing: compact ? 6 : 8,
          children: _paymentMethods.map((pm) {
            final isSelected = _paymentMethod == pm['label'];
            return Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticSystem.lightTap();
                  setState(() => _paymentMethod = pm['label'] as String);
                },
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 10 : 12,
                    vertical: compact ? 7 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _activeColor.withValues(alpha: 0.12)
                        : AnalysisColors.layer3,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? _activeColor.withValues(alpha: 0.4)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        pm['icon'] as IconData,
                        size: compact ? 13 : 14,
                        color: isSelected
                            ? _activeColor
                            : AnalysisColors.textSecondary,
                      ),
                      SizedBox(width: compact ? 5 : 6),
                      Text(
                        pm['label'] as String,
                        style: TextStyle(
                          fontSize: compact ? 11 : 12,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? _activeColor
                              : AnalysisColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
  // ───────────────────────────────────────────────
  // SMART CHIPS
  // ───────────────────────────────────────────────

  // ───────────────────────────────────────────────
  // QUICK DETAILS (category + note + trip + scan)
  // ───────────────────────────────────────────────
  Widget _buildQuickDetails({bool compact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel('Details', compact: compact),
        SizedBox(height: compact ? 6 : 8),
        Wrap(
          spacing: compact ? 6 : 8,
          runSpacing: compact ? 6 : 8,
          children: [
            _buildDetailPill(
              icon: Icons.category_rounded,
              label: _selectedCategory.isEmpty
                  ? 'Category'
                  : _selectedCategory.split('>').last.trim(),
              isActive: _selectedCategory.isNotEmpty,
              onTap: _showCategorySheet,
              compact: compact,
            ),
            _buildDetailPill(
              icon: Icons.edit_note_rounded,
              label: _note.isEmpty ? 'Note' : 'Note added',
              isActive: _note.isNotEmpty,
              onTap: _showNoteSheet,
              compact: compact,
            ),
            _buildDetailPill(
              icon: Icons.flight_takeoff_rounded,
              label: _selectedTripId == null ? 'Trip' : 'Trip linked',
              isActive: _selectedTripId != null,
              onTap: _showTripSheet,
              compact: compact,
            ),
            _buildDetailPill(
              icon: Icons.document_scanner_rounded,
              label: _receiptPath == null ? 'Scan' : 'Receipt scanned',
              isActive: _receiptPath != null,
              onTap: _scanReceipt,
              compact: compact,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailPill({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    bool compact = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SpacingTokens.rFull),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 14,
            vertical: compact ? 7 : 8,
          ),
          decoration: BoxDecoration(
            color: isActive
                ? _activeColor.withValues(alpha: 0.15)
                : AnalysisColors.layer3,
            borderRadius: BorderRadius.circular(SpacingTokens.rFull),
            border: isActive
                ? Border.all(color: _activeColor.withValues(alpha: 0.3))
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: compact ? 15 : 16,
                color: isActive ? _activeColor : AnalysisColors.textSecondary,
              ),
              SizedBox(width: compact ? 6 : 8),
              Text(
                label,
                style: TextTokens.textTheme.labelLarge?.copyWith(
                  color: isActive ? _activeColor : AnalysisColors.textSecondary,
                  fontSize: compact ? 12 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────
  // SHEETS
  // ───────────────────────────────────────────────
  void _showCategorySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AnalysisColors.layer2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SpacingTokens.r8),
        ),
      ),
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          expand: false,
          builder: (ctx2, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AnalysisColors.layer4,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Select Category',
                  style: TextTokens.textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: CategoryConstants.rootCategories.length,
                    itemBuilder: (context, index) {
                      final root = CategoryConstants.rootCategories[index];
                      final subs = CategoryConstants.getChildren(root.name);
                      return ExpansionTile(
                        title: Text(
                          root.name,
                          style: TextTokens.textTheme.titleLarge,
                        ),
                        leading: Icon(root.icon, color: root.color),
                        onExpansionChanged: (expanded) {
                          if (expanded && subs.isEmpty) {
                            setState(() => _selectedCategory = root.fullPath);
                            Navigator.pop(context);
                          }
                        },
                        children: [
                          // Root category itself as option
                          ListTile(
                            title: Text(
                              '${root.name} (General)',
                              style: TextStyle(
                                color: AnalysisColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            leading: Icon(
                              root.icon,
                              size: 18,
                              color: root.color.withValues(alpha: 0.6),
                            ),
                            contentPadding: const EdgeInsets.only(left: 60),
                            onTap: () {
                              setState(() => _selectedCategory = root.fullPath);
                              Navigator.pop(context);
                            },
                          ),
                          ...subs.map(
                            (sub) => ListTile(
                              title: Text(sub.name),
                              leading: Icon(
                                sub.icon,
                                size: 18,
                                color: sub.color,
                              ),
                              contentPadding: const EdgeInsets.only(left: 60),
                              onTap: () {
                                setState(
                                  () => _selectedCategory = sub.fullPath,
                                );
                                Navigator.pop(context);
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDateSheet() async {
    // First show quick-select bottom sheet, then fall through to full picker
    final quickResult = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: AnalysisColors.layer2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final now = DateTime.now();
        final options = [
          {'label': 'Today', 'date': now},
          {'label': 'Yesterday', 'date': now.subtract(const Duration(days: 1))},
          {
            'label': '2 days ago',
            'date': now.subtract(const Duration(days: 2)),
          },
          {
            'label': '3 days ago',
            'date': now.subtract(const Duration(days: 3)),
          },
        ];
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Select Date', style: TextTokens.textTheme.headlineMedium),
              const SizedBox(height: 16),
              ...options.map(
                (o) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    o['label'] as String,
                    style: TextStyle(color: AnalysisColors.textPrimary),
                  ),
                  subtitle: Text(
                    DateFormat('EEEE, d MMM').format(o['date'] as DateTime),
                    style: TextStyle(
                      color: AnalysisColors.textTertiary,
                      fontSize: 12,
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, o['date'] as DateTime),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.calendar_month_rounded,
                  color: AnalysisColors.accentPrimary,
                ),
                title: Text(
                  'Pick from calendar',
                  style: TextStyle(color: AnalysisColors.accentPrimary),
                ),
                onTap: () => Navigator.pop(ctx, DateTime(0)), // sentinel
              ),
            ],
          ),
        );
      },
    );

    if (quickResult == null) return;

    if (quickResult.year == 0) {
      // Full date picker — check mounted first
      if (!mounted) return;
      final picked = await showDatePicker(
        context: context,
        initialDate: _selectedDate,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
        builder: (ctx, child) => Theme(
          data: AppTheme.darkTheme.copyWith(
            colorScheme: ColorScheme.dark(
              primary: _activeColor,
              surface: AnalysisColors.layer3,
              onSurface: AnalysisColors.textPrimary,
            ),
          ),
          child: child!,
        ),
      );
      if (picked != null && mounted) setState(() => _selectedDate = picked);
    } else {
      setState(() => _selectedDate = quickResult);
    }
  }

  void _showNoteSheet() {
    _noteCtrl.text = _note;
    showModalBottomSheet(
      context: context,
      backgroundColor: AnalysisColors.layer2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add Note', style: TextTokens.textTheme.headlineMedium),
            const SizedBox(height: 20),
            TextField(
              controller: _noteCtrl,
              autofocus: true,
              maxLines: 3,
              style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Enter details...',
                hintStyle: TextStyle(color: AnalysisColors.textTertiary),
                filled: true,
                fillColor: AnalysisColors.layer3,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            PremiumButton(
              label: 'Done',
              onTap: () {
                setState(() => _note = _noteCtrl.text);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showTripSheet() {
    final state = Provider.of<AppState>(context, listen: false);
    final activeTrips = state.trips
        .where((t) => t.status != 'completed')
        .toList();
    if (activeTrips.isEmpty) {
      AppToast.show(
        context,
        'No active trips found. Create one in the Trips tab!',
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: AnalysisColors.layer2,
      builder: (ctx) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Select Trip', style: TextTokens.textTheme.headlineMedium),
          const SizedBox(height: 10),
          ListTile(
            title: Text(
              'None',
              style: TextStyle(color: AnalysisColors.textPrimary),
            ),
            onTap: () {
              setState(() => _selectedTripId = null);
              Navigator.pop(ctx);
            },
          ),
          ...activeTrips.map(
            (trip) => ListTile(
              title: Text(
                trip.name,
                style: TextStyle(color: AnalysisColors.textPrimary),
              ),
              subtitle: Text(
                '${trip.startDate != null ? DateFormat('MMM d').format(trip.startDate!) : "?"} - ${trip.endDate != null ? DateFormat('MMM d').format(trip.endDate!) : "?"}',
                style: TextStyle(color: AnalysisColors.textTertiary),
              ),
              onTap: () {
                setState(() => _selectedTripId = trip.id);
                Navigator.pop(ctx);
              },
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────
  // RECEIPT SCANNING
  // ───────────────────────────────────────────────
  Future<void> _scanReceipt() async {
    final source = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AnalysisColors.layer2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SpacingTokens.r8),
        ),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.all(SpacingTokens.p6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Scan Receipt', style: TextTokens.textTheme.headlineMedium),
            SizedBox(height: SpacingTokens.p4),
            ListTile(
              leading: Icon(
                Icons.camera_alt_rounded,
                color: AnalysisColors.accentPrimary,
              ),
              title: Text('Take Photo', style: TextTokens.textTheme.bodyLarge),
              subtitle: Text(
                'Use camera to scan a receipt',
                style: TextTokens.textTheme.bodySmall,
              ),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: Icon(
                Icons.photo_library_rounded,
                color: AnalysisColors.accentSecondary,
              ),
              title: Text(
                'Choose from Gallery',
                style: TextTokens.textTheme.bodyLarge,
              ),
              subtitle: Text(
                'Pick a saved receipt image',
                style: TextTokens.textTheme.bodySmall,
              ),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            SizedBox(height: SpacingTokens.p2),
          ],
        ),
      ),
    );
    if (source == null) return;
    if (!mounted) return;
    if (source == 'camera') {
      if (!await PermissionService.requestCamera(context)) return;
    } else {
      if (!await PermissionService.requestGallery(context)) return;
    }
    if (!mounted) return;
    setState(() => _isSaving = true);
    try {
      final catPaths = CategoryConstants.defaultCategories
          .map((c) => c.fullPath)
          .toList();
      final result = await OCRService.instance.scanReceipt(
        useGallery: source == 'gallery',
        categories: catPaths,
      );
      if (result != null) {
        final List<String> parsed = [];
        final bool usedAI = result['aiPowered'] == true;
        setState(() {
          _receiptPath = result['imagePath'];
          if (result['amount'] != null) {
            final double amt = (result['amount'] as num).toDouble();
            String val = amt.toString();
            if (val.endsWith('.0')) val = val.substring(0, val.length - 2);
            _amountStr = val;
            _isExpense = true;
            parsed.add('₹$val');
          }
          if (result['category'] != null && _selectedCategory.isEmpty) {
            _selectedCategory = result['category'];
            parsed.add(_selectedCategory.split('>').last.trim());
          }
          if (result['merchantName'] != null && _titleCtrl.text.isEmpty) {
            _titleCtrl.text = result['merchantName'];
            _title = _titleCtrl.text;
            parsed.add(_title);
          }
          if (result['note'] != null && (result['note'] as String).isNotEmpty) {
            _note = result['note'];
          }
          if (result['parsedDate'] != null) {
            _selectedDate = result['parsedDate'];
            parsed.add(DateFormat('d MMM').format(_selectedDate));
          }
        });
        if (mounted) {
          final prefix = usedAI ? 'AI: ' : 'OCR: ';
          AppToast.show(
            context,
            parsed.isNotEmpty
                ? '$prefix${parsed.join(' · ')}'
                : '${prefix}Scanned — could not auto-detect fields',
            type: parsed.isNotEmpty ? 'success' : 'info',
          );
        }
      }
    } catch (e) {
      if (mounted) AppToast.show(context, 'Scan failed: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ───────────────────────────────────────────────
  // SAVE
  // ───────────────────────────────────────────────
  String _friendlySaveError(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('no column named tags') ||
        text.contains('no column named is_flagged')) {
      return 'Database update applied. Please tap save again.';
    }
    return 'Could not save transaction. Please try again.';
  }

  void _validateAndSave() async {
    if (_isSaving) return;
    if (_amountStr == '0' || _amountStr == '0.') {
      AppToast.show(context, 'Enter an amount to continue', type: 'info');
      return;
    }
    if (_selectedCategory.isEmpty) {
      AppToast.show(context, 'Please select a category');
      _showCategorySheet();
      return;
    }
    setState(() => _isSaving = true);
    final amount = double.tryParse(_amountStr) ?? 0.0;
    if (amount <= 0) {
      if (mounted) {
        AppToast.show(context, 'Enter a valid amount', type: 'info');
      }
      setState(() => _isSaving = false);
      return;
    }
    final entryTitle = _title.isNotEmpty
        ? _title
        : (_note.isNotEmpty ? _note.split('\n').first : null);

    try {
      final state = Provider.of<AppState>(context, listen: false);
      final now = DateTime.now();
      final eventDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        now.hour,
        now.minute,
      );

      if (_isExpense) {
        await state.addExpense(
          title: entryTitle ?? 'Expense',
          amount: amount,
          category: _selectedCategory,
          date: eventDate,
          notes: _note.isNotEmpty ? _note : null,
          tripId: _selectedTripId,
          receiptPath: _receiptPath,
          paymentMethod: _paymentMethod,
        );
      } else {
        await state.addIncome(
          title: entryTitle ?? 'Income',
          amount: amount,
          category: _selectedCategory,
          date: eventDate,
          notes: _note.isNotEmpty ? _note : null,
          receiptPath: _receiptPath,
          paymentMethod: _paymentMethod,
        );
      }
      if (mounted) {
        HapticSystem.success();
        Navigator.pop(context);
        AppToast.show(context, 'Transaction saved successfully', type: 'success');
      }
    } catch (e) {
      debugPrint('Save transaction failed: $e');
      if (mounted) {
        HapticSystem.error();
        AppToast.show(context, _friendlySaveError(e), type: 'error');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
