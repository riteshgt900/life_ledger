import 'package:flutter/material.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';

class TravelExpansionScreen extends StatelessWidget {
  const TravelExpansionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Travel Ledger', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        children: [
          Text('Travel Tools', style: TextTokens.textTheme.titleLarge),
          const SizedBox(height: SpacingTokens.p4),
          _tile(context, 'Packing Lists', 'Checklist synced to your trip', Icons.checklist_rounded, AnalysisColors.accentPrimary),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'Forex Tracker', 'Track exchange rates', Icons.currency_exchange_rounded, AnalysisColors.income),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'Day Planner', 'Day-by-day trip itinerary', Icons.event_note_rounded, AnalysisColors.accentTertiary),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, String title, String subtitle, IconData icon, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(SpacingTokens.p4),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 26)),
          const SizedBox(width: SpacingTokens.p4),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextTokens.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
          ])),
          Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary),
        ],
      ),
    );
  }
}
