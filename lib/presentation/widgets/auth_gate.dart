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
      return const Scaffold(backgroundColor: AppTheme.primaryDark);
    }

    if (_isLocked && _isEnabled) {
      return Scaffold(
        backgroundColor: AppTheme.primaryDark,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline_rounded, size: 80, color: AppTheme.accentPurple),
              const SizedBox(height: 24),
              const Text(
                'Life Ledger Locked',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _authenticate,
                icon: const Icon(Icons.fingerprint),
                label: const Text('Unlock'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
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
