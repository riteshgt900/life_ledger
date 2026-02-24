import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';

class FireCalculatorScreen extends StatefulWidget {
  const FireCalculatorScreen({super.key});

  @override
  State<FireCalculatorScreen> createState() => _FireCalculatorScreenState();
}

class _FireCalculatorScreenState extends State<FireCalculatorScreen> {
  double _monthlyExpenses = 50000;
  double _withdrawalRate = 4.0; // 4% rule
  double _currentAge = 30;
  double _expectedReturn = 10.0; // 10% expected return on investments
  double _currentSaved = 0; // We'll pull from netWorth if available

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = Provider.of<AppState>(context, listen: false);
      // Auto-fill from state
      if (state.netWorth > 0) {
        setState(() => _currentSaved = state.netWorth);
      }
      if (state.monthlyExpense > 0) {
        setState(() => _monthlyExpenses = state.monthlyExpense);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    
    // FIRE Calculations
    final annualExpenses = _monthlyExpenses * 12;
    final fireNumber = annualExpenses / (_withdrawalRate / 100);
    final leanFire = fireNumber * 0.7; // Example: 70% of standard FIRE
    final coastFire = fireNumber * 0.5; // Example: 50% of standard FIRE

    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: const Text('FIRE Calculator', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(SpacingTokens.p5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AnalysisColors.accentPrimary, AnalysisColors.income],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(SpacingTokens.r5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your FIRE Target', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: SpacingTokens.p2),
                  Text(
                    formatter.format(fireNumber),
                    style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: SpacingTokens.p2),
                  Text(
                    'Based on ${_withdrawalRate.toStringAsFixed(1)}% withdrawal rule',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: SpacingTokens.p4),
            Row(
              children: [
                Expanded(
                  child: _buildFireTierCard('Lean FIRE', formatter.format(leanFire), 'Bare essentials', AnalysisColors.layer1),
                ),
                const SizedBox(width: SpacingTokens.p3),
                Expanded(
                  child: _buildFireTierCard('Coast FIRE', formatter.format(coastFire), 'No more savings needed', AnalysisColors.layer1),
                ),
              ],
            ),
            const SizedBox(height: SpacingTokens.p5),
            Text('Variables', style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: SpacingTokens.p3),

            _buildSliderParams(
              title: 'Monthly Expenses',
              valueDisplay: formatter.format(_monthlyExpenses),
              value: _monthlyExpenses,
              min: 10000,
              max: 500000,
              onChanged: (v) => setState(() => _monthlyExpenses = v),
            ),
            _buildSliderParams(
              title: 'Safe Withdrawal Rate',
              valueDisplay: '${_withdrawalRate.toStringAsFixed(1)}%',
              value: _withdrawalRate,
              min: 2.0,
              max: 8.0,
              onChanged: (v) => setState(() => _withdrawalRate = v),
            ),
            _buildSliderParams(
              title: 'Expected Avg Return',
              valueDisplay: '${_expectedReturn.toStringAsFixed(1)}%',
              value: _expectedReturn,
              min: 4.0,
              max: 20.0,
              onChanged: (v) => setState(() => _expectedReturn = v),
            ),
            _buildSliderParams(
              title: 'Current Age',
              valueDisplay: '${_currentAge.toInt()} yrs',
              value: _currentAge,
              min: 18,
              max: 80,
              onChanged: (v) => setState(() => _currentAge = v),
            ),
            
            const SizedBox(height: SpacingTokens.p4),
            Container(
              padding: const EdgeInsets.all(SpacingTokens.p4),
              decoration: BoxDecoration(
                color: AnalysisColors.layer2,
                borderRadius: BorderRadius.circular(SpacingTokens.r4),
                border: Border.all(color: AnalysisColors.borderDefault),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Progress', style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold)),
                  const SizedBox(height: SpacingTokens.p3),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Current Saved', style: TextStyle(color: AnalysisColors.textTertiary)),
                      Text(formatter.format(_currentSaved), style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: SpacingTokens.p2),
                  LinearProgressIndicator(
                    value: fireNumber > 0 ? (_currentSaved / fireNumber).clamp(0.0, 1.0) : 0,
                    backgroundColor: AnalysisColors.layer0,
                    valueColor: AlwaysStoppedAnimation<Color>(AnalysisColors.income),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: SpacingTokens.p2),
                  Text(
                    fireNumber > 0 ? '${((_currentSaved / fireNumber) * 100).toStringAsFixed(1)}% to goal' : '0%',
                    style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildFireTierCard(String title, String amount, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(SpacingTokens.p4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(SpacingTokens.r4),
        border: Border.all(color: AnalysisColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: SpacingTokens.p1),
          Text(amount, style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: SpacingTokens.p1),
          Text(subtitle, style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildSliderParams({
    required String title,
    required String valueDisplay,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SpacingTokens.p3),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: AnalysisColors.textSecondary, fontWeight: FontWeight.w600)),
              Text(valueDisplay, style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AnalysisColors.accentPrimary,
              inactiveTrackColor: AnalysisColors.layer2,
              thumbColor: AnalysisColors.accentPrimary,
              overlayColor: AnalysisColors.accentPrimary.withOpacity(0.2),
              trackHeight: 4,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
