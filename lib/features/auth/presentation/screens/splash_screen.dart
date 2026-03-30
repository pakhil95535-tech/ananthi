import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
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
      if (kDebugMode) print('SplashScreen: Found token.');
      _isLoggedIn = true; // Assume logged in if token exists
      
      // Attempt verification in background, but don't block login if it's just a network error
      try {
        await ApiService.instance.getVideoCount();
        if (kDebugMode) print('SplashScreen: Session verified!');
      } catch (e) {
        if (kDebugMode) print('SplashScreen: Verification failed (might be offline): $e');
        if (e is ApiException && (e.statusCode == 401 || e.statusCode == 403)) {
          if (kDebugMode) print('SplashScreen: Unauthorized, clearing token.');
          await SessionService.instance.clear();
          _isLoggedIn = false;
        }
      }
    } else {
      if (kDebugMode) print('SplashScreen: No token found.');
      _isLoggedIn = false;
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  theme.colorScheme.primary.withValues(alpha: 0.05),
                ],
              ),
            ),
          ),
          Center(
            child: AnimatedSplashScreen(
              duration: 3000,
              splashIconSize: 300,
              splash: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                        'assets/avanthi.png',
                        width: 240,
                        fit: BoxFit.contain,
                      )
                      .animate(
                        onPlay: (controller) =>
                            controller.repeat(reverse: true),
                      )
                      .scale(
                        begin: const Offset(1, 1),
                        end: const Offset(1.05, 1.05),
                        duration: 2000.ms,
                        curve: Curves.easeInOut,
                      )
                      .animate()
                      .fadeIn(duration: 800.ms)
                      .shimmer(
                        delay: 1000.ms,
                        duration: 2000.ms,
                        color: Colors.white60,
                      ),
                ],
              ),
              nextScreen: _isLoggedIn
                  ? const HomeDashboardScreen()
                  : const LoginScreen(),
              splashTransition: SplashTransition.fadeTransition,
              backgroundColor: Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}
