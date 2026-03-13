import 'package:life_ledger/core/theme/color_tokens.dart';
import 'dart:ui';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/color_tokens.dart';
import 'core/theme/spacing.dart';
import 'core/theme/theme_schedule.dart';
import 'core/utils/app_state.dart';
import 'core/services/notification_service.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/finance/finance_hub_screen.dart';
import 'presentation/screens/life_os/life_os_hub_screen.dart';
import 'presentation/screens/you/you_screen.dart';
import 'presentation/screens/add_event/add_event_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/widgets/auth_gate.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/settings/custom_theme_screen.dart';
import 'core/utils/haptic_system.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (Platform.isAndroid) {
    try {
      await FlutterDisplayMode.setHighRefreshRate();
    } catch (e) {
      debugPrint('Failed to set high refresh rate: $e');
    }
  }

  // Initialize notification service and schedule daily expense nudge
  final notificationService = NotificationService();
  await notificationService.init();
  await notificationService.scheduleDailyExpenseNudge();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..initialize(),
      child: const LifeLedgerApp(),
    ),
  );
}


class LifeLedgerApp extends StatefulWidget {
  const LifeLedgerApp({super.key});
  @override
  State<LifeLedgerApp> createState() => _LifeLedgerAppState();
}

class _LifeLedgerAppState extends State<LifeLedgerApp> {
  late ThemeSchedulerService _scheduler;

  @override
  void initState() {
    super.initState();
    _scheduler = ThemeSchedulerService(
      onApplyPreset: (key) async {
        final state = Provider.of<AppState>(context, listen: false);
        await state.setThemePreset(key);
      },
    );
  }

  @override
  void dispose() {
    _scheduler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        // Update scheduler whenever AppState changes
        _scheduler.update(
          enabled: state.scheduleEnabled,
          rules: state.scheduleRules
              .map((r) => ThemeScheduleRule.fromJson(r))
              .toList(),
        );
        return MaterialApp(
          title: 'Life Ledger',
          debugShowCheckedModeBanner: false,
          showPerformanceOverlay: state.showPerformanceOverlay,
          theme: AppTheme.darkTheme,
          home: const SplashScreen(),
          routes: {
            '/custom_theme': (context) => const CustomThemeScreen(),
          },
        );
      }
    );
  }
}

/// Checks onboarding status and shows the right screen
class AppEntryPoint extends StatefulWidget {
  const AppEntryPoint({super.key});

  @override
  State<AppEntryPoint> createState() => _AppEntryPointState();
}

class _AppEntryPointState extends State<AppEntryPoint> {
  bool? _onboardingDone;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _onboardingDone = prefs.getBool('onboarding_complete') ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_onboardingDone == null) {
      return Scaffold(
        backgroundColor: AnalysisColors.layer0,
        body: Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary)),
      );
    }

    if (!_onboardingDone!) {
      return OnboardingScreen(
        onComplete: () => setState(() => _onboardingDone = true),
      );
    }

    return const AuthGate(child: MainShell());
  }
}

/// Main shell with floating glass bottom navigation
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<AppState, int>(
      selector: (context, state) => state.currentTabIndex,
      builder: (context, currentTabIndex, _) {
        final screens = const [
          HomeScreen(),
          FinanceHubScreen(),
          SizedBox(), // Placeholder for center FAB
          LifeOSHubScreen(),
          YouScreen(),
        ];

        return Scaffold(
          extendBody: true,
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              // 1. Main Content
              IndexedStack(index: currentTabIndex, children: screens),

              // 2. Floating Bottom Bar
              Positioned(
                left: SpacingTokens.p4,
                right: SpacingTokens.p4,
                bottom: SpacingTokens.p4,
                child: _buildFloatingNavBar(context, currentTabIndex),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatingNavBar(BuildContext context, int currentTabIndex) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(SpacingTokens.r5),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p2),
          decoration: BoxDecoration(
            color: AnalysisColors.layer1.withOpacity(0.90),
            borderRadius: BorderRadius.circular(SpacingTokens.r5),
            border: Border.all(color: AnalysisColors.borderDefault.withOpacity(0.5), width: 0.5),
            boxShadow: [
              BoxShadow(color: AnalysisColors.layer0.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10), spreadRadius: -5),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _navItem(context, Icons.home_rounded,                    'Home',    0, currentTabIndex),
              _navItem(context, Icons.account_balance_wallet_rounded,  'Finance', 1, currentTabIndex),

              // Centre FAB (Add)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: GestureDetector(
                  onTap: () {
                    HapticSystem.mediumConfirm();
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const FractionallySizedBox(
                        heightFactor: 0.92,
                        child: AddEventScreen(),
                      ),
                    );
                  },
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AnalysisColors.accentPrimary.withOpacity(0.5), blurRadius: 12, offset: const Offset(0, 4))],
                      border: Border.all(color: AnalysisColors.textPrimary.withValues(alpha: 0.2), width: 1),
                    ),
                    child: Icon(Icons.add_rounded, color: AnalysisColors.textPrimary, size: 30),
                  )
                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.08, 1.08),
                    duration: 1200.ms,
                    curve: Curves.easeInOut,
                  ),
                ),
              ),

              _navItem(context, Icons.self_improvement_rounded, 'Life',    3, currentTabIndex),
              _navItem(context, Icons.manage_accounts_rounded,  'You',     4, currentTabIndex),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(BuildContext context, IconData icon, String label, int index, int currentTabIndex) {
    final isActive = currentTabIndex == index;
    final color = isActive ? AnalysisColors.accentPrimary : AnalysisColors.textTertiary;

    final tooltips = {
      0: 'Home — Dashboard & overview',
      1: 'Finance — Budget, bills & transactions',
      3: 'Life — Wellness, travel & growth',
      4: 'You — Net worth, settings & profile',
    };

    return Expanded(
      child: Tooltip(
        message: tooltips[index] ?? label,
        preferBelow: false,
        child: GestureDetector(
          onTap: () {
            HapticSystem.lightTap();
            context.read<AppState>().setTabIndex(index);
          },
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isActive ? AnalysisColors.accentPrimary.withOpacity(0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(SpacingTokens.r3),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

