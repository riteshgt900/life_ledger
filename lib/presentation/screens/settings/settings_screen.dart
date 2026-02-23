import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../backup/backup_screen.dart';
import '../budget/budget_screen.dart';
import '../savings/savings_goal_screen.dart';
import '../search/search_screen.dart';
import '../bills/bill_reminder_screen.dart';
import '../debt/debt_screen.dart';
import 'ai_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _appLockEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _appLockEnabled = prefs.getBool('app_lock_enabled') ?? false;
      });
    }
  }

  Future<void> _toggleAppLock(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('app_lock_enabled', value);
    setState(() => _appLockEnabled = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(
            floating: true,
            backgroundColor: AppTheme.primaryDark,
            title: Text('Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          ),
          SliverToBoxAdapter(child: _buildProfileCard(context)),
          SliverToBoxAdapter(child: _buildSection(context)),
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    final state = Provider.of<AppState>(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.person_rounded, size: 28, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                    child: const Text(
                      'Life Ledger',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${state.totalEventCount} events recorded',
                    style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  ),
                  Text(
                    '${state.trips.length} trips',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Security', style: TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
          ),
          SwitchListTile(
            value: _appLockEnabled,
            onChanged: _toggleAppLock,
            activeColor: AppTheme.accentPurple,
            contentPadding: EdgeInsets.zero,
            title: const Text('App Lock (Biometric)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
            subtitle: const Text('Require fingerprint/face to unlock', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.accentPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.fingerprint_rounded, color: AppTheme.accentPurple, size: 20),
            ),
          ),
          const Divider(color: AppTheme.dividerColor, height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Intelligence', style: TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
          ),
          _settingsTile(
            icon: Icons.auto_awesome,
            iconColor: AppTheme.accentPurple,
            title: 'AI Configuration',
            subtitle: 'Manage Gemini API Key & Features',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AISettingsScreen()),
              );
            },
          ),
          const Divider(color: AppTheme.dividerColor, height: 24),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Finance', style: TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
          ),
          _settingsTile(
            icon: Icons.account_balance_wallet_rounded,
            iconColor: AppTheme.accentGreen,
            title: 'Budget Manager',
            subtitle: 'Set monthly limits per category',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BudgetScreen()),
              );
            },
          ),
          _settingsTile(
            icon: Icons.handshake_rounded,
            iconColor: AppTheme.accentOrange,
            title: 'Debt Manager',
            subtitle: 'Track lending & borrowing',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DebtScreen()),
              );
            },
          ),
          _settingsTile(
            icon: Icons.savings_rounded,
            iconColor: AppTheme.accentBlue,
            title: 'Savings Goals',
            subtitle: 'Track your savings targets',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SavingsGoalScreen()),
              );
            },
          ),
          _settingsTile(
            icon: Icons.search_rounded,
            iconColor: AppTheme.accentPurple,
            title: 'Smart Search',
            subtitle: 'Find any event instantly',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
          _settingsTile(
            icon: Icons.notifications_active_rounded,
            iconColor: AppTheme.accentRed,
            title: 'Bill Reminders',
            subtitle: 'Track recurring bills & due dates',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BillReminderScreen()),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Data', style: TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
          ),
          _settingsTile(
            icon: Icons.upload_rounded,
            iconColor: AppTheme.accentBlue,
            title: 'Export Data (JSON)',
            subtitle: 'Export all data as JSON file',
            onTap: () => _exportData(context),
          ),
          _settingsTile(
            icon: Icons.table_chart_rounded,
            iconColor: AppTheme.accentGreen,
            title: 'Export CSV',
            subtitle: 'Export transactions as spreadsheet',
            onTap: () => _exportCsv(context),
          ),
          _settingsTile(
            icon: Icons.download_rounded,
            iconColor: AppTheme.accentOrange,
            title: 'Import Data',
            subtitle: 'Import data from a JSON file',
            onTap: () => _importData(context),
          ),
          _settingsTile(
            icon: Icons.cloud_upload_rounded,
            iconColor: AppTheme.accentPurple,
            title: 'Google Drive Backup',
            subtitle: 'Backup & restore via Google Drive',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BackupScreen()),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('App', style: TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
          ),
          _settingsTile(
            icon: Icons.info_outline_rounded,
            iconColor: AppTheme.textSecondary,
            title: 'About',
            subtitle: 'Life Ledger v1.0.0 — Offline-first digital autobiography',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Life Ledger',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2025 — Your lifetime digital autobiography\nAll data stored locally on your device.',
                applicationIcon: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 24),
                ),
              );
            },
          ),
          _settingsTile(
            icon: Icons.shield_rounded,
            iconColor: AppTheme.accentOrange,
            title: 'Privacy',
            subtitle: 'Zero cloud, zero analytics, 100% offline',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
        title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 20),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        tileColor: AppTheme.cardDark,
      ),
    );
  }

  Future<void> _exportData(BuildContext context) async {
    try {
      final state = Provider.of<AppState>(context, listen: false);
      final data = await state.exportData();
      final json = jsonEncode(data);

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/life_ledger_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      await file.writeAsString(json);

      if (context.mounted) {
        await Share.shareXFiles(
          [XFile(file.path)],
          subject: 'Life Ledger Backup',
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _importData(BuildContext context) async {
    // Confirm before importing
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Import Data'),
        content: const Text(
          'This will replace ALL existing data with the imported file.\n\nAre you sure?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Import', style: TextStyle(color: AppTheme.accentRed)),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final state = Provider.of<AppState>(context, listen: false);
    final success = await state.importDataFromFile();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Data imported successfully!' : 'Import cancelled or failed'),
          backgroundColor: success ? AppTheme.accentGreen.withValues(alpha: 0.8) : null,
        ),
      );
    }
  }

  Future<void> _exportCsv(BuildContext context) async {
    try {
      final state = Provider.of<AppState>(context, listen: false);
      final csv = await state.exportToCsv();

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/life_ledger_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csv);

      if (context.mounted) {
        await Share.shareXFiles(
          [XFile(file.path, mimeType: 'text/csv')],
          subject: 'Life Ledger — Transaction Export',
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV export failed: $e')),
        );
      }
    }
  }
}

