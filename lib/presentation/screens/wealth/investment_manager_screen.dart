import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../domain/entities/entities.dart';
import 'package:uuid/uuid.dart';

class InvestmentManagerScreen extends StatefulWidget {
  const InvestmentManagerScreen({super.key});

  @override
  State<InvestmentManagerScreen> createState() => _InvestmentManagerScreenState();
}

class _InvestmentManagerScreenState extends State<InvestmentManagerScreen> {
  void _showAddInvestmentSheet(BuildContext context, [Investment? existing]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddInvestmentSheet(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: const Text('Investments', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddInvestmentSheet(context),
        backgroundColor: AnalysisColors.accentPrimary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Consumer<AppState>(
        builder: (context, state, _) {
          final investments = state.investments;

          if (investments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.trending_up_rounded, size: 64, color: AnalysisColors.textTertiary),
                  const SizedBox(height: SpacingTokens.p4),
                  Text('No Investments Yet', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 16)),
                  const SizedBox(height: SpacingTokens.p2),
                  Text('Track stocks, mutual funds, real estate, etc.', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 13)),
                ],
              ),
            );
          }

          final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

          // Group by Asset Class
          final map = <String, List<Investment>>{};
          for (var inv in investments) {
            map.putIfAbsent(inv.assetClass, () => []).add(inv);
          }

          double totalInvested = investments.fold(0, (sum, inv) => sum + inv.investedAmount);
          double totalCurrent = investments.fold(0, (sum, inv) => sum + inv.currentValue);
          double absoluteReturn = totalCurrent - totalInvested;
          double percentReturn = totalInvested > 0 ? (absoluteReturn / totalInvested) * 100 : 0;
          bool isPositive = absoluteReturn >= 0;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(SpacingTokens.p4),
                  child: Container(
                    padding: const EdgeInsets.all(SpacingTokens.p5),
                    decoration: BoxDecoration(
                      color: AnalysisColors.layer1,
                      borderRadius: BorderRadius.circular(SpacingTokens.r4),
                      border: Border.all(color: AnalysisColors.borderDefault),
                    ),
                    child: Column(
                      children: [
                        const Text('Portfolio Value', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: SpacingTokens.p2),
                        Text(formatter.format(totalCurrent), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                        const SizedBox(height: SpacingTokens.p3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(isPositive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, 
                              color: isPositive ? AnalysisColors.income : AnalysisColors.expense, size: 16),
                            const SizedBox(width: 4),
                            Text('${formatter.format(absoluteReturn.abs())} (${percentReturn.toStringAsFixed(2)}%)',
                              style: TextStyle(color: isPositive ? AnalysisColors.income : AnalysisColors.expense, fontWeight: FontWeight.bold)),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
              ...map.entries.map((group) {
                return SliverMainAxisGroup(
                  slivers: [
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _SliverHeaderDelegate(
                        title: _formatAssetClass(group.key),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final inv = group.value[index];
                          final returnVal = inv.currentValue - inv.investedAmount;
                          final isReturnPos = returnVal >= 0;
                          return ListTile(
                            onTap: () => _showAddInvestmentSheet(context, inv),
                            title: Text(inv.name, style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold)),
                            subtitle: Text('Invested: ${formatter.format(inv.investedAmount)}', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(formatter.format(inv.currentValue), style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
                                Text('${isReturnPos ? '+' : '-'}${formatter.format(returnVal.abs())}', 
                                  style: TextStyle(color: isReturnPos ? AnalysisColors.income : AnalysisColors.expense, fontSize: 11)),
                              ],
                            ),
                          );
                        },
                        childCount: group.value.length,
                      ),
                    ),
                    SliverToBoxAdapter(child: const SizedBox(height: SpacingTokens.p4)),
                  ],
                );
              }),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          );
        },
      ),
    );
  }

  String _formatAssetClass(String raw) {
    if (raw == 'mutual_fund') return 'Mutual Funds';
    if (raw == 'stock') return 'Stocks & Equities';
    if (raw == 'fd') return 'Fixed Deposits';
    if (raw == 'crypto') return 'Cryptocurrency';
    if (raw == 'real_estate') return 'Real Estate';
    return raw.toUpperCase();
  }
}

class _SliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String title;

  _SliverHeaderDelegate({required this.title});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AnalysisColors.layer0,
      padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p4, vertical: SpacingTokens.p2),
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 14, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  double get maxExtent => 40.0;

  @override
  double get minExtent => 40.0;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;
}

// ---------------------------------------------------------
// ADD / EDIT SHEET
// ---------------------------------------------------------

class _AddInvestmentSheet extends StatefulWidget {
  final Investment? existing;
  const _AddInvestmentSheet({this.existing});

  @override
  State<_AddInvestmentSheet> createState() => _AddInvestmentSheetState();
}

class _AddInvestmentSheetState extends State<_AddInvestmentSheet> {
  final _nameController = TextEditingController();
  final _investedController = TextEditingController();
  final _currentController = TextEditingController();
  String _assetClass = 'mutual_fund';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _nameController.text = widget.existing!.name;
      _investedController.text = widget.existing!.investedAmount.toString();
      _currentController.text = widget.existing!.currentValue.toString();
      _assetClass = widget.existing!.assetClass;
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final invested = double.tryParse(_investedController.text.trim()) ?? 0.0;
    final current = double.tryParse(_currentController.text.trim()) ?? 0.0;

    if (name.isEmpty || invested <= 0 || current < 0) return;

    setState(() => _isLoading = true);
    final state = Provider.of<AppState>(context, listen: false);

    final item = Investment(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: name,
      assetClass: _assetClass,
      investedAmount: invested,
      currentValue: current,
    );

    if (widget.existing != null) {
      await state.updateInvestment(item);
    } else {
      await state.addInvestment(item);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (widget.existing == null) return;
    final state = Provider.of<AppState>(context, listen: false);
    await state.deleteInvestment(widget.existing!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AnalysisColors.layer1,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + SpacingTokens.p4,
        left: SpacingTokens.p4,
        right: SpacingTokens.p4,
        top: SpacingTokens.p4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.existing == null ? 'Add Investment' : 'Edit Investment', 
                style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold)),
              if (widget.existing != null)
                IconButton(
                  icon: Icon(Icons.delete_outline, color: AnalysisColors.expense),
                  onPressed: _delete,
                )
            ],
          ),
          const SizedBox(height: SpacingTokens.p4),
          DropdownButtonFormField<String>(
            value: _assetClass,
            dropdownColor: AnalysisColors.layer2,
            style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: _inputDecoration('Asset Class'),
            items: const [
              DropdownMenuItem(value: 'mutual_fund', child: Text('Mutual Fund')),
              DropdownMenuItem(value: 'stock', child: Text('Stock / Equity')),
              DropdownMenuItem(value: 'fd', child: Text('Fixed Deposit')),
              DropdownMenuItem(value: 'real_estate', child: Text('Real Estate')),
              DropdownMenuItem(value: 'crypto', child: Text('Crypto')),
              DropdownMenuItem(value: 'other', child: Text('Other')),
            ],
            onChanged: (val) => setState(() => _assetClass = val!),
          ),
          const SizedBox(height: SpacingTokens.p3),
          TextField(
            controller: _nameController,
            style: TextStyle(color: AnalysisColors.textPrimary),
            decoration: _inputDecoration('Name (e.g. S&P 500)'),
          ),
          const SizedBox(height: SpacingTokens.p3),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _investedController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  decoration: _inputDecoration('Invested (\$)'),
                ),
              ),
              const SizedBox(width: SpacingTokens.p3),
              Expanded(
                child: TextField(
                  controller: _currentController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  decoration: _inputDecoration('Current Value (\$)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: SpacingTokens.p5),
          ElevatedButton(
            onPressed: _isLoading ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: AnalysisColors.accentPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: _isLoading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Save Investment', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AnalysisColors.textTertiary),
      filled: true,
      fillColor: AnalysisColors.layer0,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AnalysisColors.borderDefault)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AnalysisColors.accentPrimary, width: 2)),
    );
  }
}
