import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/entities.dart';

class WealthDashboardScreen extends StatelessWidget {
  const WealthDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: const Text('Wealth & Net Worth', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(SpacingTokens.p4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildNetWorthCard(context, state),
                      const SizedBox(height: SpacingTokens.p4),
                      Text('Asset Allocation', style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: SpacingTokens.p2),
                      _buildAssetsList(context, state),
                      const SizedBox(height: SpacingTokens.p4),
                      Text('Liabilities & Debts', style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: SpacingTokens.p2),
                      _buildLiabilitiesList(context, state),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNetWorthCard(BuildContext context, AppState state) {
    final netWorth = state.netWorth;
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(SpacingTokens.p5),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(SpacingTokens.r5),
        boxShadow: [
          BoxShadow(
            color: AnalysisColors.accentPrimary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Net Worth', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: SpacingTokens.p2),
          Text(
            formatter.format(netWorth),
            style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildAssetsList(BuildContext context, AppState state) {
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    
    // Liquid Assets (Positive Bank Balances)
    double liquidTotal = state.accounts
        .where((a) => a.accountType != 'credit_card' && a.accountType != 'loan')
        .fold(0, (sum, acc) => sum + acc.currentBalance);

    // Invested Assets (Mutual Funds, Stocks, FDs, etc)
    double investedTotal = state.investments.fold(0, (sum, inv) => sum + inv.currentValue);

    return Column(
      children: [
        _buildListTile(
          title: 'Liquid Assets',
          subtitle: 'Bank, Cash & Wallets',
          amount: formatter.format(liquidTotal),
          icon: Icons.account_balance_wallet_rounded,
          color: AnalysisColors.accentPrimary,
        ),
        _buildListTile(
          title: 'Investments',
          subtitle: 'Mutual Funds, Stocks, FDs',
          amount: formatter.format(investedTotal),
          icon: Icons.trending_up_rounded,
          color: AnalysisColors.income,
          onTap: () {
            // Navigate to Investment Manager
          },
        ),
      ],
    );
  }

  Widget _buildLiabilitiesList(BuildContext context, AppState state) {
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    
    // Credit Cards and Loans
    double liabilitiesTotal = state.accounts
        .where((a) => a.accountType == 'credit_card' || a.accountType == 'loan')
        .fold(0, (sum, acc) => sum + acc.currentBalance.abs());

    return Column(
      children: [
        _buildListTile(
          title: 'Credit Lines & Loans',
          subtitle: 'Outstanding balances',
          amount: formatter.format(liabilitiesTotal),
          icon: Icons.credit_card_rounded,
          color: AnalysisColors.expense,
        ),
      ],
    );
  }

  Widget _buildListTile({
    required String title,
    required String subtitle,
    required String amount,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: SpacingTokens.p2),
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(SpacingTokens.r4),
        border: Border.all(color: AnalysisColors.borderDefault),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
        trailing: Text(amount, style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
