import 'package:flutter/material.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import 'wishlist_screen.dart';
import 'return_tracker_screen.dart';

class ShoppingIntelligenceScreen extends StatelessWidget {
  const ShoppingIntelligenceScreen({super.key});

  void _nav(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Shopping Intelligence', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary), onPressed: () => Navigator.pop(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        children: [
          Text('Shopping Tools', style: TextTokens.textTheme.titleLarge),
          const SizedBox(height: SpacingTokens.p4),
          _tile(context, 'Wishlist', 'Track items to buy with target prices', Icons.favorite_rounded, AnalysisColors.expense, const WishlistScreen()),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'Return Tracker', 'Track return deadlines', Icons.assignment_return_rounded, AnalysisColors.accentTertiary, const ReturnTrackerScreen()),
          const SizedBox(height: SpacingTokens.p3),
          _tile(context, 'Price Alerts', 'Get notified on price drops (coming soon)', Icons.notifications_active_rounded, AnalysisColors.income, null),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, String title, String subtitle, IconData icon, Color color, Widget? destination) {
    return GestureDetector(
      onTap: destination != null ? () => _nav(context, destination) : null,
      child: GlassCard(
        padding: const EdgeInsets.all(SpacingTokens.p4),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 26)),
          const SizedBox(width: SpacingTokens.p4),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextTokens.textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(subtitle, style: TextTokens.textTheme.bodySmall?.copyWith(color: AnalysisColors.textSecondary)),
          ])),
          Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary),
        ]),
      ),
    );
  }
}
