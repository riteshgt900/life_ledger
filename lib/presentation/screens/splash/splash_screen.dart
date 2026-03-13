import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../../main.dart'; // To access AppEntryPoint

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate away after animations conclude
    Future.delayed(Duration(milliseconds: 2800), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => AppEntryPoint(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            transitionDuration: Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Glowing Glassmorphic Icon Logo
            Animate(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: AnalysisColors.accentPrimary.withValues(alpha: 0.3),
                      blurRadius: 40,
                      spreadRadius: -10,
                    ),
                    BoxShadow(
                      color: AnalysisColors.accentPurple.withValues(alpha: 0.3),
                      blurRadius: 40,
                      spreadRadius: -10,
                      offset: Offset(10, 10),
                    ),
                  ],
                  border: Border.all(
                    color: AnalysisColors.textPrimary.withValues(alpha: 0.1),
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: Image.asset(
                    'assets/images/app_icon.png',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ).scale(begin: Offset(0.5, 0.5), end: Offset(1, 1), duration: 800.ms, curve: Curves.easeOutBack)
             .fade(duration: 800.ms),
            
            SizedBox(height: 32),
            
            // App Name with Shimmer Sweep
            Animate(
              child: Text(
                "Life Ledger",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.0,
                  color: AnalysisColors.textPrimary,
                ),
              ),
            ).slideY(begin: 0.5, end: 0, duration: 800.ms, delay: 300.ms, curve: Curves.easeOutCubic)
             .fade(duration: 800.ms, delay: 300.ms)
             .shimmer(delay: 1100.ms, duration: 1200.ms, color: AnalysisColors.accentPrimary.withValues(alpha: 0.5)),
            
            SizedBox(height: 8),

            // Tagline
            Animate(
              child: Text(
                "Your Digital Autobiography",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 1.2,
                  color: AnalysisColors.textSecondary,
                ),
              ),
            ).slideY(begin: 0.5, end: 0, duration: 800.ms, delay: 500.ms, curve: Curves.easeOutCubic)
             .fade(duration: 800.ms, delay: 500.ms),
          ],
        ),
      ),
    );
  }
}
