// lib/main.dart
//
// Application entry point.
// Wraps the entire app in ProviderScope (Riverpod DI root),
// configures orientation, and applies light/dark themes.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_quest/core/theme/app_theme.dart';
import 'package:number_quest/data/services/theme_service.dart';
import 'package:number_quest/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait only – the quiz UX is designed for it
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Make the status bar transparent so the splash gradient bleeds through
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    // ProviderScope is required at the root for Riverpod to work
    const ProviderScope(
      child: NumberQuestApp(),
    ),
  );
}

class NumberQuestApp extends ConsumerWidget {
  const NumberQuestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'NumberQuest',
      debugShowCheckedModeBanner: false,

      // Material 3 light + dark themes
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,

      // Custom page transition: smooth slide instead of the default choppy one
      onGenerateRoute: (settings) => _buildRoute(settings),

      // Splash screen is the launch point; it navigates to HomeScreen
      home: const SplashScreen(),
    );
  }

  /// Applies a subtle fade+slide transition to every route in the app.
  Route<dynamic> _buildRoute(RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        // The actual page widget is resolved via the normal navigator stack;
        // since we use Navigator.push/pushReplacement with MaterialPageRoute
        // in individual screens, this fallback is rarely triggered. It's here
        // as a safety net for any named-route navigation.
        return settings.arguments as Widget? ?? const SizedBox.shrink();
      },
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          ),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          ),
        );
      },
    );
  }
}
