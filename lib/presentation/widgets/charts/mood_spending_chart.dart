import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';

class MoodSpendingChart extends StatelessWidget {
  const MoodSpendingChart({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: Provider.of<AppState>(context, listen: false).getMoodSpendingStats(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));

        final data = snapshot.data!;
        if (data.isEmpty) {
          return SizedBox(
            height: 100,
            child: Center(child: Text('No mood data available', style: TextStyle(color: AnalysisColors.textTertiary))),
          );
        }

        return AspectRatio(
          aspectRatio: 1.5,
          child: Padding(
            padding: EdgeInsets.only(top: 16),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: data.map((e) => (e['avg_spent'] as num).toDouble()).reduce((a, b) => a > b ? a : b) * 1.2,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AnalysisColors.layer2,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final item = data[groupIndex];
                      return BarTooltipItem(
                        '${_moodLabel(item['mood_score'] as int)}\n',
                        TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold),
                        children: [
                          TextSpan(
                            text: NumberFormat.simpleCurrency(name: 'INR', decimalDigits: 0).format(rod.toY),
                            style: TextStyle(color: AnalysisColors.accentPurple),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value < 0 || value >= data.length) return SizedBox.shrink();
                        final score = data[value.toInt()]['mood_score'] as int;
                        return Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Icon(_moodIcon(score), size: 16, color: _moodColor(score)),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: data.asMap().entries.map((e) {
                  final index = e.key;
                  final item = e.value;
                  final avg = (item['avg_spent'] as num).toDouble();
                  final score = item['mood_score'] as int;
                  
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: avg,
                        color: _moodColor(score),
                        width: 16,
                        borderRadius: BorderRadius.circular(4),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: avg * 0, // No background needed really
                          color: AnalysisColors.layer2,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _moodIcon(int score) {
    switch (score) {
      case 1: return Icons.sentiment_very_dissatisfied_rounded;
      case 2: return Icons.sentiment_dissatisfied_rounded;
      case 3: return Icons.sentiment_neutral_rounded;
      case 4: return Icons.sentiment_satisfied_rounded;
      case 5: return Icons.sentiment_very_satisfied_rounded;
      default: return Icons.help_outline_rounded;
    }
  }

  String _moodLabel(int score) {
    switch (score) {
      case 1: return 'Awful';
      case 2: return 'Bad';
      case 3: return 'Okay';
      case 4: return 'Good';
      case 5: return 'Great';
      default: return 'Unknown';
    }
  }

  Color _moodColor(int score) {
    switch (score) {
      case 1: return AnalysisColors.expense;
      case 2: return AnalysisColors.accentTertiary;
      case 3: return AnalysisColors.catEducation;
      case 4: return AnalysisColors.accentPrimary;
      case 5: return AnalysisColors.income;
      default: return AnalysisColors.textTertiary;
    }
  }
}
