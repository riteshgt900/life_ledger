import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';
import '../../../infrastructure/services/google_drive_service.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final GoogleDriveService _driveService = GoogleDriveService();
  GoogleSignInAccount? _currentUser;
  bool _isLoading = false;
  List<drive.File> _backups = [];
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _checkSignIn();
  }

  Future<void> _checkSignIn() async {
    final account = await _driveService.signIn(); // Try silent sign-in logic if service supports it, or just init
    // Actually service.signIn() triggers interactive.
    // We should check if already signed in. 
    // GoogleSignIn.signInSilently() is internal to service? 
    // Let's just setState with current user if possible.
    setState(() => _currentUser = _driveService.currentUser);
    if (_currentUser != null) {
      _loadBackups();
    }
  }

  Future<void> _signIn() async {
    setState(() => _isLoading = true);
    final account = await _driveService.signIn();
    setState(() {
      _currentUser = account;
      _isLoading = false;
    });
    if (account != null) {
      _loadBackups();
    }
  }

  Future<void> _signOut() async {
    await _driveService.signOut();
    setState(() {
      _currentUser = null;
      _backups = [];
    });
  }

  Future<void> _loadBackups() async {
    setState(() => _isLoading = true);
    final files = await _driveService.listBackups();
    setState(() {
      _backups = files;
      _isLoading = false;
    });
  }

  Future<void> _backup() async {
    if (_currentUser == null) return;

    setState(() {
      _isLoading = true;
      _statusMessage = 'Exporting data...';
    });

    try {
      final state = Provider.of<AppState>(context, listen: false);
      final data = await state.exportData(); // Need to expose from AppState
      final jsonString = jsonEncode(data);

      setState(() => _statusMessage = 'Uploading to Drive...');
      final success = await _driveService.uploadBackup(jsonString);

      if (success) {
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Backup successful!')),
            );
        }
        await _loadBackups();
      } else {
        throw Exception('Upload failed');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Backup failed: $e'), backgroundColor: AppTheme.accentRed),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
        _statusMessage = null;
      });
    }
  }

  Future<void> _restore(String fileId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        title: const Text('Restore Backup?', style: TextStyle(color: AppTheme.accentRed)),
        content: const Text(
          'This will overwrite ALL current data with the backup.\nThis action cannot be undone.',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true), 
            child: const Text('Restore', style: TextStyle(color: AppTheme.accentRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoading = true;
      _statusMessage = 'Downloading backup...';
    });

    try {
      final jsonString = await _driveService.downloadBackup(fileId);
      if (jsonString == null) throw Exception('Download failed');

      setState(() => _statusMessage = 'Importing data...');
      final state = Provider.of<AppState>(context, listen: false);
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      
      await state.importData(data); // Need to expose from AppState

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Restore successful! App will reload data.')),
        );
        Navigator.pop(context); // Go back to prevent stale state issues
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Restore failed: $e'), backgroundColor: AppTheme.accentRed),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
            _isLoading = false;
            _statusMessage = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        title: const Text('Google Drive Backup', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _isLoading && _statusMessage != null
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: AppTheme.accentBlue),
                const SizedBox(height: 16),
                Text(_statusMessage!, style: const TextStyle(color: AppTheme.textMuted)),
              ],
            ),
          )
        : Column(
            children: [
              _buildAccountCard(),
              if (_currentUser != null) ...[
                const SizedBox(height: 20),
                _buildActionButtons(),
                const SizedBox(height: 20),
                Expanded(child: _buildBackupsList()),
              ],
            ],
          ),
    );
  }

  Widget _buildAccountCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.cloud_upload_rounded, color: AppTheme.accentBlue, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentUser?.email ?? 'Not connected',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                ),
                Text(
                  _currentUser != null ? 'Connected to Google Drive' : 'Sign in to backup data',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          if (_currentUser == null)
            ElevatedButton(
              onPressed: _signIn,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              child: const Text('Connect'),
            )
          else
            IconButton(
              onPressed: _signOut,
              icon: const Icon(Icons.logout_rounded, color: AppTheme.accentRed),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _backup,
        icon: const Icon(Icons.backup_rounded),
        label: const Text('Backup Now'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentBlue,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildBackupsList() {
    if (_backups.isEmpty) {
      return const Center(child: Text('No backups found', style: TextStyle(color: AppTheme.textMuted)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('Previous Backups', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _backups.length,
            itemBuilder: (context, index) {
              final file = _backups[index];
              return ListTile(
                leading: const Icon(Icons.history_rounded, color: AppTheme.textSecondary),
                title: Text(file.name ?? 'Unknown Backup', style: const TextStyle(color: Colors.white)),
                subtitle: Text(
                  file.createdTime != null 
                    ? DateFormat.yMMMd().add_jm().format(file.createdTime!) 
                    : 'Unknown date',
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
                trailing: TextButton(
                  onPressed: _isLoading ? null : () => _restore(file.id!),
                  child: const Text('Restore', style: TextStyle(color: AppTheme.accentOrange)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
