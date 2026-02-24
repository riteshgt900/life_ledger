import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../infrastructure/services/biometric_service.dart';
import '../../core/theme/app_theme.dart';

class AuthGate extends StatefulWidget {
  final Widget child;

  const AuthGate({super.key, required this.child});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> with WidgetsBindingObserver {
  bool _isLocked = true;
  bool _isEnabled = false;
  bool _isLoading = true;
  final BiometricService _authService = BiometricService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAuth();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (_isEnabled) {
        setState(() => _isLocked = true);
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_isEnabled && _isLocked) {
        _authenticate();
      }
    }
  }

  Future<void> _checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _isEnabled = prefs.getBool('app_lock_enabled') ?? false;

    if (!_isEnabled) {
      if (mounted) setState(() { _isLocked = false; _isLoading = false; });
    } else {
      await _authenticate();
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _authenticate() async {
    bool authenticated = await _authService.authenticate();
    if (mounted) {
      setState(() => _isLocked = !authenticated);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(backgroundColor: AnalysisColors.layer0);
    }

    if (_isLocked && _isEnabled) {
      return Scaffold(
        backgroundColor: AnalysisColors.layer0,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline_rounded, size: 80, color: AnalysisColors.accentPurple),
              SizedBox(height: 24),
              Text(
                'Life Ledger Locked',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AnalysisColors.textPrimary),
              ),
              SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _authenticate,
                icon: Icon(Icons.fingerprint),
                label: Text('Unlock'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AnalysisColors.accentPurple,
                  foregroundColor: AnalysisColors.textPrimary,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return widget.child;
  }
}
