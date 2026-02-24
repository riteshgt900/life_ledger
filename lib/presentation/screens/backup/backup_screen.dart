import 'package:life_ledger/core/theme/color_tokens.dart';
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
                SnackBar(content: Text('Backup successful!')),
            );
        }
        await _loadBackups();
      } else {
        throw Exception('Upload failed');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Backup failed: $e'), backgroundColor: AnalysisColors.expense),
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
        alignment: Alignment.topCenter,
        backgroundColor: AnalysisColors.layer2,
        title: Text('Restore Backup?', style: TextStyle(color: AnalysisColors.expense)),
        content: Text(
          'This will overwrite ALL current data with the backup.\nThis action cannot be undone.',
          style: TextStyle(color: AnalysisColors.textPrimary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true), 
            child: Text('Restore', style: TextStyle(color: AnalysisColors.expense, fontWeight: FontWeight.bold)),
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
            SnackBar(content: Text('Restore successful! App will reload data.')),
        );
        Navigator.pop(context); // Go back to prevent stale state issues
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Restore failed: $e'), backgroundColor: AnalysisColors.expense),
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
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        backgroundColor: AnalysisColors.layer0,
        title: Text('Google Drive Backup', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _isLoading && _statusMessage != null
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: AnalysisColors.accentPrimary),
                SizedBox(height: 16),
                Text(_statusMessage!, style: TextStyle(color: AnalysisColors.textTertiary)),
              ],
            ),
          )
        : Column(
            children: [
              _buildAccountCard(),
              if (_currentUser != null) ...[
                SizedBox(height: 20),
                _buildActionButtons(),
                SizedBox(height: 20),
                Expanded(child: _buildBackupsList()),
              ],
            ],
          ),
    );
  }

  Widget _buildAccountCard() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AnalysisColors.layer2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AnalysisColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AnalysisColors.textPrimary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.cloud_upload_rounded, color: AnalysisColors.accentPrimary, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentUser?.email ?? 'Not connected',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AnalysisColors.textPrimary),
                ),
                Text(
                  _currentUser != null ? 'Connected to Google Drive' : 'Sign in to backup data',
                  style: TextStyle(fontSize: 12, color: AnalysisColors.textTertiary),
                ),
              ],
            ),
          ),
          if (_currentUser == null)
            ElevatedButton(
              onPressed: _signIn,
              style: ElevatedButton.styleFrom(backgroundColor: AnalysisColors.textPrimary, foregroundColor: AnalysisColors.layer0),
              child: Text('Connect'),
            )
          else
            IconButton(
              onPressed: _signOut,
              icon: Icon(Icons.logout_rounded, color: AnalysisColors.expense),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _backup,
        icon: Icon(Icons.backup_rounded),
        label: Text('Backup Now'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AnalysisColors.accentPrimary,
          foregroundColor: AnalysisColors.textPrimary,
          minimumSize: Size(double.infinity, 50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildBackupsList() {
    if (_backups.isEmpty) {
      return Center(child: Text('No backups found', style: TextStyle(color: AnalysisColors.textTertiary)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text('Previous Backups', style: TextStyle(fontWeight: FontWeight.bold, color: AnalysisColors.textTertiary)),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _backups.length,
            itemBuilder: (context, index) {
              final file = _backups[index];
              return ListTile(
                leading: Icon(Icons.history_rounded, color: AnalysisColors.textSecondary),
                title: Text(file.name ?? 'Unknown Backup', style: TextStyle(color: AnalysisColors.textPrimary)),
                subtitle: Text(
                  file.createdTime != null 
                    ? DateFormat.yMMMd().add_jm().format(file.createdTime!) 
                    : 'Unknown date',
                  style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12),
                ),
                trailing: TextButton(
                  onPressed: _isLoading ? null : () => _restore(file.id!),
                  child: Text('Restore', style: TextStyle(color: AnalysisColors.accentTertiary)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
