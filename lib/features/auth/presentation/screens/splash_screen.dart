import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'login_screen.dart';
import '../../../student/presentation/screens/home_dashboard_screen.dart';
import '../../../../core/services/session_service.dart';
import '../../../../core/network/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isLoggedIn = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final token = await SessionService.instance.getToken();
    if (token != null && token.isNotEmpty) {
      try {
        await ApiService.instance.me();
        _isLoggedIn = true;
      } catch (_) {
        await SessionService.instance.clear();
        _isLoggedIn = false;
      }
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return AnimatedSplashScreen(
      duration: 3000,
      splashIconSize: 250,
      splash: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/avanthi.png',
              width: 200,
              fit: BoxFit.contain,
            )
                .animate()
                .fadeIn(duration: 1000.ms, curve: Curves.easeIn)
                .scale(
                  begin: const Offset(0.7, 0.7),
                  end: const Offset(1.0, 1.0),
                  duration: 1000.ms,
                  curve: Curves.elasticOut,
                )
                .shimmer(
                  delay: 1200.ms,
                  duration: 1800.ms,
                  color: Colors.white54,
                ),
          ],
        ),
      ),
      nextScreen: _isLoggedIn ? const HomeDashboardScreen() : const LoginScreen(),
      splashTransition: SplashTransition.fadeTransition,
      backgroundColor: Colors.white,
    );
  }
}
