// lib/presentation/screens/splash_screen.dart
//
// Animated splash screen shown on first app launch.
// Fades out after 2.5 seconds and navigates to HomeScreen.

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:number_quest/presentation/screens/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate after animation completes
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: const HomeScreen(),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.tertiary,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── Logo Icon ───────────────────────────────────────────
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.headphones_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.3, 0.3),
                      duration: 700.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 400.ms),

                const Gap(24),

                // ── App Name ────────────────────────────────────────────
                Text(
                  'NumberQuest',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 500.ms)
                    .slideY(begin: 0.3, delay: 400.ms),

                const Gap(8),

                // ── Tagline in 3 languages ───────────────────────────────
                _TaglineCycler()
                    .animate()
                    .fadeIn(delay: 700.ms, duration: 500.ms),

                const Gap(60),

                // ── Loading dots ─────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    return Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        shape: BoxShape.circle,
                      ),
                    )
                        .animate(
                          onPlay: (c) => c.repeat(reverse: true),
                        )
                        .scaleXY(
                          begin: 0.6,
                          end: 1.0,
                          duration: 600.ms,
                          delay: Duration(milliseconds: 800 + i * 150),
                          curve: Curves.easeInOut,
                        )
                        .fadeIn(delay: Duration(milliseconds: 800 + i * 150));
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cycles through the tagline in Arabic → French → English.
class _TaglineCycler extends StatefulWidget {
  @override
  State<_TaglineCycler> createState() => _TaglineCyclerState();
}

class _TaglineCyclerState extends State<_TaglineCycler> {
  final _taglines = const [
    'تعلّم الأرقام بالاستماع',         // Arabic
    'Apprends les chiffres en écoutant', // French
    'Learn numbers by listening',         // English
  ];
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _startCycle();
  }

  void _startCycle() async {
    await Future.delayed(const Duration(milliseconds: 900));
    for (int i = 1; i < _taglines.length; i++) {
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 550));
      if (!mounted) return;
      setState(() => _index = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          ),
        );
      },
      child: Text(
        _taglines[_index],
        key: ValueKey(_index),
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withOpacity(0.85),
            ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
