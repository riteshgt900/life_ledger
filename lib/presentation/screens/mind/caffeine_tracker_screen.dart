import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class CaffeineTrackerScreen extends StatefulWidget {
  const CaffeineTrackerScreen({super.key});

  @override
  State<CaffeineTrackerScreen> createState() => _CaffeineTrackerScreenState();
}

class _CaffeineTrackerScreenState extends State<CaffeineTrackerScreen> {
  
  final List<Map<String, dynamic>> _drinkOptions = [
    {'name': 'Espresso', 'mg': 63, 'icon': Icons.coffee_maker_rounded},
    {'name': 'Filter Coffee', 'mg': 120, 'icon': Icons.local_cafe_rounded},
    {'name': 'Black Tea', 'mg': 47, 'icon': Icons.emoji_food_beverage_rounded},
    {'name': 'Green Tea', 'mg': 28, 'icon': Icons.energy_savings_leaf_rounded},
    {'name': 'Energy Drink', 'mg': 160, 'icon': Icons.bolt_rounded},
    {'name': 'Cola', 'mg': 34, 'icon': Icons.local_drink_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      body: SafeArea(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(SpacingTokens.p4),
                  children: [
                    _buildHalfLifeEstimator(),
                    const SizedBox(height: SpacingTokens.p6),
                    Text('Log Drink', style: TextTokens.textTheme.titleMedium),
                    const SizedBox(height: SpacingTokens.p4),
                    _buildDrinkGrid(),
                    const SizedBox(height: SpacingTokens.p6),
                    Text('Today\'s Intake', style: TextTokens.textTheme.titleMedium),
                    const SizedBox(height: SpacingTokens.p4),
                    _buildTodayLogs(),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p2, vertical: SpacingTokens.p2),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
          Text('Caffeine Tracker', style: TextTokens.textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _buildHalfLifeEstimator() {
    final state = context.watch<AppState>();
    final logs = state.todayCaffeineLogs;
    final totalMg = logs.fold<int>(0, (sum, log) => sum + log.caffeineMg);

    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p5),
      child: Column(
        children: [
          Text('Total Intake', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
          const SizedBox(height: SpacingTokens.p2),
          Text('${totalMg}mg', style: TextTokens.textTheme.headlineMedium?.copyWith(color: AnalysisColors.expenseDim)),
          const SizedBox(height: SpacingTokens.p2),
          Text(totalMg < 400 ? 'Within safe limits (FDA < 400mg)' : 'Exceeds recommended limits!', style: TextTokens.textTheme.bodySmall?.copyWith(color: totalMg < 400 ? AnalysisColors.income : AnalysisColors.expense)),
        ],
      ),
    );
  }

  Widget _buildDrinkGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: SpacingTokens.p3,
        mainAxisSpacing: SpacingTokens.p3,
        childAspectRatio: 0.9,
      ),
      itemCount: _drinkOptions.length,
      itemBuilder: (context, index) {
        final opt = _drinkOptions[index];
        return GestureDetector(
          onTap: () => _addDrink(opt['name'], opt['mg']),
          child: GlassCard(
            padding: const EdgeInsets.all(SpacingTokens.p2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(opt['icon'], color: AnalysisColors.expenseDim, size: 28),
                const SizedBox(height: SpacingTokens.p2),
                Text(opt['name'], style: TextTokens.textTheme.labelMedium, textAlign: TextAlign.center),
                const SizedBox(height: 2),
                Text('${opt['mg']}mg', style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTodayLogs() {
    final entries = context.watch<AppState>().todayCaffeineLogs;
    if (entries.isEmpty) {
      return Center(child: Text('No caffeine logged today.', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)));
    }

    return Column(
      children: entries.map((e) {
         final timeStr = DateFormat('h:mm a').format(e.datetime);
         
         return Padding(
           padding: const EdgeInsets.only(bottom: SpacingTokens.p3),
           child: GlassCard(
             padding: const EdgeInsets.all(SpacingTokens.p4),
             child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AnalysisColors.expenseDim.withOpacity(0.1), shape: BoxShape.circle),
                    child: Icon(Icons.local_cafe_rounded, color: AnalysisColors.expenseDim, size: 20),
                  ),
                  const SizedBox(width: SpacingTokens.p4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.drinkType, style: TextTokens.textTheme.titleMedium),
                        Text(timeStr, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
                      ],
                    ),
                  ),
                  Text('${e.caffeineMg}mg', style: TextTokens.textTheme.labelLarge),
                  const SizedBox(width: SpacingTokens.p2),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: AnalysisColors.expenseDim),
                    onPressed: () {
                      context.read<AppState>().deleteCaffeineLog(e.id);
                    },
                  )
                ],
             ),
           ),
         );
      }).toList(),
    );
  }

  void _addDrink(String name, int mg) {
    final now = DateTime.now();
    final stateDate = context.read<AppState>().selectedDate;
    final logDate = DateTime(stateDate.year, stateDate.month, stateDate.day, now.hour, now.minute);

    final log = CaffeineLog(
      id: const Uuid().v4(),
      datetime: logDate,
      drinkType: name,
      caffeineMg: mg,
    );
    context.read<AppState>().saveCaffeineLog(log);
  }
}
