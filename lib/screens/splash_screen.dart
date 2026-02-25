import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_theme.dart';
import '../config/app_constants.dart';
import '../widgets/app_logo.dart';
import 'business/select_business_screen.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Splash screen akan otomatis pindah setelah animasi logo selesai
  }

  Future<void> _checkSetupStatus() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
    final hasSetup = prefs.getBool('has_setup') ?? false;

    final appProvider = Provider.of<AppProvider>(context, listen: false);
    await appProvider.checkLoginStatus();

    if (!mounted) return;

    // Priority 1: Check if onboarding needed
    if (!onboardingCompleted) {
      Navigator.pushReplacementNamed(context, '/onboarding');
      return;
    }

    // Priority 2: Check if quick setup needed
    if (!hasSetup) {
      Navigator.pushReplacementNamed(context, '/quick-setup');
      return;
    }

    // Priority 3: Guest mode or logged in
    if (appProvider.currentBusiness != null) {
      Navigator.pushReplacementNamed(context, '/main');
    } else if (appProvider.isLoggedIn) {
      await appProvider.loadUserData();
      Navigator.pushReplacementNamed(context, '/select-business');
    } else {
      // Load guest business
      await appProvider.loadGuestBusiness();
      if (mounted && appProvider.currentBusiness != null) {
        Navigator.pushReplacementNamed(context, '/main');
      } else {
        Navigator.pushReplacementNamed(context, '/quick-setup');
      }
    }
  }

  /// Callback saat animasi logo selesai, lanjutkan ke pengecekan status
  void _onLogoAnimationComplete() {
    if (mounted) {
      _checkSetupStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primaryColor, AppTheme.primaryDark],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Logo
              AnimatedAppLogo(
                size: 140,
                onAnimationComplete: _onLogoAnimationComplete,
              ),
              const SizedBox(height: 48),
              // Loading Indicator
              if (_isLoading)
                SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.9),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
