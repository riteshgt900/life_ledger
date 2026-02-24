import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/entities.dart';
import '../../../core/enums/app_enums.dart';
import '../../../core/constants/category_constants.dart';
import '../../widgets/charts/mood_spending_chart.dart';
import '../../../core/services/ai_service.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          backgroundColor: AppTheme.primaryDark,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                backgroundColor: AppTheme.primaryDark,
                title: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Analytics', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                        Text(
                          DateFormat('MMMM yyyy').format(state.selectedDate),
                          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.chevron_left, color: AppTheme.textMuted),
                      onPressed: () => state.goToPreviousMonth(),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, color: AppTheme.textMuted),
                      onPressed: () {
                         if (state.selectedDate.isBefore(DateTime(DateTime.now().year, DateTime.now().month, 1))) {
                            state.goToNextMonth();
                         }
                      }
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.auto_awesome, color: AppTheme.accentPurple),
                    tooltip: 'AI Insights',
                    onPressed: () => _showAIInsights(context, state),
                  ),
                ],
              ),
              SliverToBoxAdapter(child: _buildOverviewCards(state)),
              SliverToBoxAdapter(child: _buildSavingsIndicator(state)),
              SliverToBoxAdapter(child: _build6MonthChart(state)),
              SliverToBoxAdapter(child: _buildSpendingHeatmap(context, state)),
              SliverToBoxAdapter(child: _buildCategoryChart(state)),
              SliverToBoxAdapter(child: _buildMoodChart(state)),
              SliverToBoxAdapter(child: _buildCategoryList(state)),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverviewCards(AppState state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _overviewCard('Total Income', state.monthlyIncome, AppTheme.accentGreen, Icons.trending_up_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _overviewCard('Total Expense', state.monthlyExpense, AppTheme.accentRed, Icons.trending_down_rounded)),
        ],
      ),
    );
  }

  Widget _overviewCard(String label, double amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.15), color.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(Icons.arrow_forward_rounded, size: 12, color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(label, style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.8), fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Money.fromRupees(amount).format(),
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsIndicator(AppState state) {
    final savings = state.monthlySavings;
    final rate = state.monthlyIncome > 0 ? (savings / state.monthlyIncome * 100) : 0;
    final color = savings >= 0 ? AppTheme.accentGreen : AppTheme.accentRed;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Row(
          children: [
            // Progress ring
            SizedBox(
              width: 60,
              height: 60,
              child: Stack(
                children: [
                  CircularProgressIndicator(
                    value: state.monthlyIncome > 0 ? (state.monthlyExpense / state.monthlyIncome).clamp(0, 1) : 0,
                    backgroundColor: AppTheme.dividerColor,
                    valueColor: AlwaysStoppedAnimation(color),
                    strokeWidth: 6,
                    strokeCap: StrokeCap.round,
                  ),
                  Center(
                    child: Text(
                      '${rate.toStringAsFixed(0)}%',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    savings >= 0 ? 'Monthly Savings' : 'Monthly Deficit',
                    style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Money.fromRupees(savings.abs()).format(showSign: true),
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChart(AppState state) {
    final categories = state.categoryBreakdown;
    if (categories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('No expense data to chart', style: TextStyle(color: AppTheme.textMuted))),
      );
    }

    final total = categories.fold<double>(0, (sum, c) => sum + ((c['total'] as num?)?.toDouble() ?? 0));

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Spending by Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 50,
                  sections: categories.take(8).map((cat) {
                    final amount = (cat['total'] as num?)?.toDouble() ?? 0;
                    final pct = total > 0 ? (amount / total * 100) : 0;
                    final catName = (cat['category'] as String?) ?? 'Other';
                    final color = _getCategoryColor(catName);

                    return PieChartSectionData(
                      value: amount,
                      title: '${pct.toStringAsFixed(0)}%',
                      titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                      color: color,
                      radius: 35,
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(AppState state) {
    final categories = state.categoryBreakdown;
    if (categories.isEmpty) return const SizedBox.shrink();

    final total = categories.fold<double>(0, (sum, c) => sum + ((c['total'] as num?)?.toDouble() ?? 0));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Category Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const SizedBox(height: 12),
            ...categories.map((cat) {
              final catName = (cat['category'] as String?) ?? 'Other';
              final amount = (cat['total'] as num?)?.toDouble() ?? 0;
              final count = (cat['count'] as int?) ?? 0;
              final pct = total > 0 ? (amount / total) : 0.0;
              final color = _getCategoryColor(catName);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            catName,
                            style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '$count txn · ${(pct * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Money.fromRupees(amount).format(),
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: AppTheme.dividerColor,
                        valueColor: AlwaysStoppedAnimation(color),
                        minHeight: 4,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String categoryPath) {
    for (final cat in CategoryConstants.defaultCategories.reversed) {
      if (categoryPath.contains(cat.name)) return cat.color;
    }
    return AppTheme.accentBlue;
  }

  Widget _build6MonthChart(AppState state) {
    final data = state.last6MonthsSummary;
    if (data.isEmpty) return const SizedBox.shrink();

    final maxVal = data.fold<double>(0, (m, d) {
      final income = (d['income'] as double);
      final expense = (d['expense'] as double);
      return [m, income, expense].reduce((a, b) => a > b ? a : b);
    });

    const monthNames = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('6-Month Comparison', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const SizedBox(height: 4),
            Row(children: [
              _dot(AppTheme.accentGreen), const SizedBox(width: 4), const Text('Income', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              const SizedBox(width: 12),
              _dot(AppTheme.accentRed), const SizedBox(width: 4), const Text('Expense', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ]),
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxVal > 0 ? maxVal * 1.2 : 1000,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (x, meta) {
                          final idx = x.toInt();
                          if (idx < 0 || idx >= data.length) return const SizedBox.shrink();
                          final month = data[idx]['month'] as int;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(monthNames[month - 1], style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (v) => const FlLine(color: AppTheme.dividerColor, strokeWidth: 0.5),
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(data.length, (i) {
                    final income = (data[i]['income'] as double);
                    final expense = (data[i]['expense'] as double);
                    return BarChartGroupData(
                      x: i,
                      groupVertically: false,
                      barRods: [
                        BarChartRodData(
                          toY: income,
                          color: AppTheme.accentGreen.withValues(alpha: 0.8),
                          width: 10,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                        BarChartRodData(
                          toY: expense,
                          color: AppTheme.accentRed.withValues(alpha: 0.8),
                          width: 10,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                      barsSpace: 3,
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color) => Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle));

  Widget _buildSpendingHeatmap(BuildContext context, AppState state) {
    final year = state.heatmapYear;
    final month = state.heatmapMonth;
    final data = state.dailySpending;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final firstWeekday = DateTime(year, month, 1).weekday; // 1=Mon,7=Sun
    final maxSpend = data.values.fold<double>(0, (m, v) => v > m ? v : m);

    const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const monthNames = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

    Color cellColor(double amount) {
      if (amount <= 0) return AppTheme.cardDark;
      if (maxSpend <= 0) return AppTheme.accentGreen;
      final ratio = (amount / maxSpend).clamp(0.0, 1.0);
      if (ratio < 0.25) return const Color(0xFF2E7D32);
      if (ratio < 0.50) return const Color(0xFFF9A825);
      if (ratio < 0.75) return const Color(0xFFEF6C00);
      return const Color(0xFFC62828);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with nav
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Spending Heatmap', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                Row(children: [
                  GestureDetector(
                    onTap: () {
                      final prev = month == 1 ? 12 : month - 1;
                      final prevYear = month == 1 ? year - 1 : year;
                      state.changeHeatmapMonth(prevYear, prev);
                    },
                    child: const Icon(Icons.chevron_left_rounded, color: AppTheme.textMuted, size: 24),
                  ),
                  Text('${monthNames[month - 1]} $year', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
                  GestureDetector(
                    onTap: () {
                      final next = month == 12 ? 1 : month + 1;
                      final nextYear = month == 12 ? year + 1 : year;
                      state.changeHeatmapMonth(nextYear, next);
                    },
                    child: const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 24),
                  ),
                ]),
              ],
            ),
            const SizedBox(height: 12),

            // Day labels
            Row(children: dayLabels.map((d) => Expanded(
              child: Center(child: Text(d, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted, fontWeight: FontWeight.w600))),
            )).toList()),
            const SizedBox(height: 6),

            // Calendar grid
            ...List.generate(6, (week) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: List.generate(7, (dow) {
                    final cellIndex = week * 7 + dow;
                    final day = cellIndex - (firstWeekday - 1) + 1;
                    if (day < 1 || day > daysInMonth) {
                      return const Expanded(child: SizedBox(height: 32));
                    }
                    final amount = data[day] ?? 0;
                    final color = cellColor(amount);
                    final isToday = day == DateTime.now().day &&
                        month == DateTime.now().month &&
                        year == DateTime.now().year;

                    return Expanded(
                      child: Tooltip(
                        message: amount > 0 ? '₹${amount.toStringAsFixed(0)}' : 'No spending',
                        child: GestureDetector(
                          onTap: amount > 0 ? () => _showTransactionsForDay(context, DateTime(year, month, day)) : null,
                          child: Container(
                            height: 32,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(6),
                              border: isToday ? Border.all(color: AppTheme.accentBlue, width: 2) : null,
                            ),
                            child: Center(
                              child: Text(
                                '$day',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                                  color: amount > 0 ? Colors.white : AppTheme.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),

            const SizedBox(height: 12),
            // Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Low', style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
                const SizedBox(width: 6),
                ...[const Color(0xFF2E7D32), const Color(0xFFF9A825), const Color(0xFFEF6C00), const Color(0xFFC62828)].map(
                  (c) => Container(width: 16, height: 10, margin: const EdgeInsets.symmetric(horizontal: 2), decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
                ),
                const SizedBox(width: 6),
                const Text('High', style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodChart(AppState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mood vs Spending', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            const MoodSpendingChart(),
          ],
        ),
      ),
    );
  }

  void _showTransactionsForDay(BuildContext context, DateTime date) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.primaryDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => FutureBuilder<List<LifeEvent>>(
          future: Provider.of<AppState>(context, listen: false).getEventsForDay(date),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: AppTheme.accentPurple));
            }

            final events = snapshot.data ?? [];
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.dividerColor, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 16),
                Text(
                  DateFormat('MMMM d, yyyy').format(date),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 16),
                if (events.isEmpty)
                  const Expanded(child: Center(child: Text('No events here.', style: TextStyle(color: AppTheme.textMuted))))
                else
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        final isExpense = event.eventType == EventType.expense;
                        final amount = event.financialDetail?.amount ?? 0;
                        final color = isExpense ? AppTheme.accentRed : AppTheme.accentGreen;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.dividerColor),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: color.withValues(alpha: 0.1),
                                child: Icon(isExpense ? Icons.shopping_bag_rounded : Icons.account_balance_wallet_rounded, color: color, size: 20),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(event.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                                    const SizedBox(height: 4),
                                    Text(event.category, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                                  ],
                                ),
                              ),
                              Text(
                                Money.fromRupees(amount).format(showSign: true),
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showAIInsights(BuildContext context, AppState state) async {
    // Check if AI is ready
    final aiService = AIService();
    await aiService.initialize();
    
    if (!context.mounted) return;

    if (!aiService.isReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please configure AI Key in Settings first')),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _AIInsightDialog(
        income: state.monthlyIncome,
        expense: state.monthlyExpense,
        categories: state.categoryBreakdown,
        date: state.selectedDate,
        aiService: aiService,
      ),
    );
  }
}

class _AIInsightDialog extends StatefulWidget {
  final double income;
  final double expense;
  final List<Map<String, dynamic>> categories;
  final DateTime date;
  final AIService aiService;

  const _AIInsightDialog({
    super.key,
    required this.income,
    required this.expense,
    required this.categories,
    required this.date,
    required this.aiService,
  });

  @override
  State<_AIInsightDialog> createState() => _AIInsightDialogState();
}

class _AIInsightDialogState extends State<_AIInsightDialog> {
  String? _insight;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final result = await widget.aiService.generateMonthlyAnalysis(
        widget.income,
        widget.expense,
        widget.categories,
        widget.date,
      );
      if (mounted) setState(() { _insight = result; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.cardDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppTheme.accentPurple, width: 1)),
      title: const Row(
        children: [
          Icon(Icons.auto_awesome, color: AppTheme.accentPurple),
          SizedBox(width: 8),
          Text('AI Monthly Report', style: TextStyle(color: Colors.white)),
        ],
      ),
      content: _loading 
          ? const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: AppTheme.accentPurple)))
          : _error != null
              ? Text(_error!, style: const TextStyle(color: AppTheme.accentRed))
              : SingleChildScrollView(
                  child: Text(_insight!, style: const TextStyle(color: AppTheme.textSecondary, height: 1.5)),
                ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close', style: TextStyle(color: AppTheme.textPrimary)),
        ),
      ],
    );
  }
}
