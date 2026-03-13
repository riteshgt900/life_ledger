import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/components/glass_card.dart';
import '../../../core/utils/app_state.dart';
import '../backup/backup_screen.dart';
import '../settings/ai_settings_screen.dart';
import '../settings/appearance_settings_screen.dart';
import '../tools/export_screen.dart';
import '../wealth/wealth_dashboard_screen.dart';
import '../wealth/investment_manager_screen.dart';
import '../wealth/fire_calculator_screen.dart';

class YouScreen extends StatefulWidget {
  const YouScreen({super.key});
  @override State<YouScreen> createState() => _YouScreenState();
}

class _YouScreenState extends State<YouScreen> {
  bool _appLockEnabled = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _appLockEnabled = p.getBool('app_lock_enabled') ?? false);
    });
  }

  Future<void> _toggleAppLock(bool val) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('app_lock_enabled', val);
    if (mounted) setState(() => _appLockEnabled = val);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          backgroundColor: AnalysisColors.layer0,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: AnalysisColors.layer0,
                floating: true,
                title: Text('You', style: TextTokens.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
              SliverToBoxAdapter(child: _buildNetWorthCard(context, state)),
              SliverToBoxAdapter(child: _buildWealthSection(context)),
              SliverToBoxAdapter(child: _buildPrefsSection(context, state)),
              SliverToBoxAdapter(child: _buildDataSection(context)),
              SliverToBoxAdapter(child: _buildSecuritySection()),
              SliverToBoxAdapter(child: _buildAboutSection(context)),
              SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),
        );
      },
    );
  }

  // ── Net Worth Hero ──────────────────────────────────────────────────────────
  Widget _buildNetWorthCard(BuildContext context, AppState state) {
    final nw = state.netWorth;
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final nwCard = Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p2, SpacingTokens.p4, 0),
      child: GlassCard(
        gradient: AppTheme.cardGradient,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Net Worth', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textSecondary)),
            Container(padding: EdgeInsets.all(8), decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.manage_accounts_rounded, color: AnalysisColors.textPrimary, size: 20)),
          ]),
          SizedBox(height: SpacingTokens.p3),
          ShaderMask(
            shaderCallback: (b) => AppTheme.primaryGradient.createShader(b),
            child: Text(fmt.format(nw), style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white)),
          ),
          SizedBox(height: SpacingTokens.p2),
          Row(children: [
            Icon(Icons.account_balance_wallet_rounded, size: 12, color: AnalysisColors.textTertiary),
            SizedBox(width: 4),
            Text('${state.accounts.length} accounts · ${state.investments.length} investments',
                style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary)),
          ]),
        ]),
      ),
    );

    return Animate(child: nwCard).fade(duration: 600.ms).slideY(begin: 0.05, end: 0);
  }

  // ── Section helpers ─────────────────────────────────────────────────────────
  Widget _buildSectionTitle(String t) => Padding(
    padding: EdgeInsets.fromLTRB(SpacingTokens.p4, SpacingTokens.p5, SpacingTokens.p4, SpacingTokens.p2),
    child: Text(t.toUpperCase(), style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textTertiary, letterSpacing: 1.2)),
  );

  Widget _tile({required IconData icon, required Color color, required String title, required String sub, required VoidCallback onTap}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(SpacingTokens.p4, 0, SpacingTokens.p4, SpacingTokens.p2),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        tileColor: AnalysisColors.layer2,
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withOpacity(0.14), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: color)),
        title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
        subtitle: Text(sub, style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
        trailing: Icon(Icons.chevron_right_rounded, color: AnalysisColors.textTertiary, size: 18),
      ),
    );
  }

  // ── Wealth Section ──────────────────────────────────────────────────────────
  Widget _buildWealthSection(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildSectionTitle('Wealth'),
      _tile(icon: Icons.account_balance_rounded, color: AnalysisColors.accentPrimary, title: 'Wealth Dashboard', sub: 'Accounts, net worth & balances', onTap: () => _nav(context, const WealthDashboardScreen())),
      _tile(icon: Icons.trending_up_rounded, color: AnalysisColors.income, title: 'Investments', sub: 'Stocks, MF, gold & more', onTap: () => _nav(context, const InvestmentManagerScreen())),
      _tile(icon: Icons.local_fire_department_rounded, color: AnalysisColors.expense, title: 'FIRE Calculator', sub: 'Financial independence planner', onTap: () => _nav(context, const FireCalculatorScreen())),
    ]);
  }

  // ── Preferences Section ─────────────────────────────────────────────────────
  Widget _buildPrefsSection(BuildContext context, AppState state) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildSectionTitle('Preferences'),
      _tile(icon: Icons.palette_rounded, color: AnalysisColors.accentPrimary, title: 'Appearance', sub: 'Theme, colors & font', onTap: () => _nav(context, AppearanceSettingsScreen())),
      _tile(icon: Icons.auto_awesome_rounded, color: AnalysisColors.accentPurple, title: 'AI Configuration', sub: 'Gemini API key & model', onTap: () => _nav(context, AISettingsScreen())),
    ]);
  }

  // ── Data Section ────────────────────────────────────────────────────────────
  Widget _buildDataSection(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildSectionTitle('Data'),
      _tile(icon: Icons.cloud_upload_rounded, color: AnalysisColors.accentPurple, title: 'Google Drive Backup', sub: 'Backup & restore your data', onTap: () => _nav(context, BackupScreen())),
      _tile(icon: Icons.download_rounded, color: AnalysisColors.accentTertiary, title: 'Export Data', sub: 'JSON, CSV & share', onTap: () => _nav(context, ExportScreen())),
    ]);
  }

  // ── Security Section ────────────────────────────────────────────────────────
  Widget _buildSecuritySection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildSectionTitle('Security'),
      Padding(
        padding: EdgeInsets.fromLTRB(SpacingTokens.p4, 0, SpacingTokens.p4, SpacingTokens.p2),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          tileColor: AnalysisColors.layer2,
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: AnalysisColors.accentPurple.withOpacity(0.14), borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.fingerprint_rounded, size: 20, color: AnalysisColors.accentPurple)),
          title: Text('App Lock', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
          subtitle: Text('Biometric / PIN protection', style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
          trailing: Switch(value: _appLockEnabled, onChanged: _toggleAppLock, activeColor: AnalysisColors.accentPurple),
        ),
      ),
    ]);
  }

  // ── About Section ───────────────────────────────────────────────────────────
  Widget _buildAboutSection(BuildContext context) {
    final state = context.read<AppState>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildSectionTitle('App'),
      _tile(icon: Icons.info_outline_rounded, color: AnalysisColors.textSecondary, title: 'About Life Ledger', sub: 'v1.0.0 — Your lifetime digital autobiography',
          onTap: () => showAboutDialog(context: context, applicationName: 'Life Ledger', applicationVersion: '1.0.0',
              applicationLegalese: '© 2025 — All data stored locally on your device.',
              applicationIcon: Container(width: 48, height: 48, decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.auto_stories_rounded, color: AnalysisColors.textPrimary, size: 24)))),
      _tile(icon: Icons.shield_rounded, color: AnalysisColors.accentTertiary, title: 'Privacy', sub: 'Zero cloud, zero analytics, 100% offline', onTap: () {}),
      Padding(
        padding: EdgeInsets.fromLTRB(SpacingTokens.p4, 0, SpacingTokens.p4, SpacingTokens.p2),
        child: SwitchListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          tileColor: AnalysisColors.layer2,
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          value: state.showPerformanceOverlay,
          onChanged: (_) => state.togglePerformanceOverlay(),
          activeColor: AnalysisColors.income,
          secondary: Container(width: 40, height: 40, decoration: BoxDecoration(color: AnalysisColors.income.withOpacity(0.14), borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.speed_rounded, size: 20, color: AnalysisColors.income)),
          title: Text('Performance Overlay', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AnalysisColors.textPrimary)),
          subtitle: Text('Flutter GPU & render stats', style: TextStyle(fontSize: 11, color: AnalysisColors.textTertiary)),
        ),
      ),
    ]);
  }

  void _nav(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}
