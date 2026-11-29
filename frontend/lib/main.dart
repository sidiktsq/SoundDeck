import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'models/audio_asset_model.dart';
import 'models/upload_job_model.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/main_navigation_shell.dart';
import 'screens/converter/conversion_detail_screen.dart';
import 'screens/library/audio_detail_screen.dart';
import 'screens/uploads/upload_detail_screen.dart';
import 'screens/history/activity_history_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: SoundDeckApp()));
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const MainNavigationShell(initialIndex: 0),
    ),
    GoRoute(
      path: '/converter',
      builder: (context, state) => const MainNavigationShell(initialIndex: 1),
    ),
    GoRoute(
      path: '/library',
      builder: (context, state) => const MainNavigationShell(initialIndex: 2),
    ),
    GoRoute(
      path: '/uploads',
      builder: (context, state) => const MainNavigationShell(initialIndex: 3),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const MainNavigationShell(initialIndex: 4),
    ),
    GoRoute(
      path: '/conversion-detail',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>?;
        return ConversionDetailScreen(conversionData: data);
      },
    ),
    GoRoute(
      path: '/audio-detail',
      builder: (context, state) {
        final asset = state.extra as AudioAssetModel?;
        return AudioDetailScreen(asset: asset);
      },
    ),
    GoRoute(
      path: '/upload-detail',
      builder: (context, state) {
        final job = state.extra as UploadJobModel?;
        return UploadDetailScreen(job: job);
      },
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const ActivityHistoryScreen(),
    ),
  ],
);

class SoundDeckApp extends StatelessWidget {
  const SoundDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SoundDeck - Roblox Audio Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}
