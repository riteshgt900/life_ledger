import 'package:flutter/material.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';

class DocumentVaultScreen extends StatelessWidget {
  const DocumentVaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Document Vault', style: TextTokens.textTheme.headlineSmall),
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
          Text('Documents & Relationships', style: TextTokens.textTheme.titleLarge),
          const SizedBox(height: SpacingTokens.p4),
          _tile('Document Vault', 'Passports, insurance & certificates', Icons.lock_rounded, AnalysisColors.accentPrimary),
          const SizedBox(height: SpacingTokens.p3),
          _tile('Expiry Reminders', 'Track document & subscription expiry', Icons.event_available_rounded, AnalysisColors.expense),
          const SizedBox(height: SpacingTokens.p3),
          _tile('Gift Log', 'Track gifts given & received', Icons.card_giftcard_rounded, AnalysisColors.catFood),
          const SizedBox(height: SpacingTokens.p3),
          _tile('Social Ledger', 'Favors, loans & social notes', Icons.people_rounded, AnalysisColors.income),
        ],
      ),
    );
  }

  Widget _tile(String title, String subtitle, IconData icon, Color color) {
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
