import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gastos_app/screens/main_shell.dart';
import 'package:gastos_app/widgets/disclaimer_card.dart';
import 'package:gastos_app/widgets/hero_icon_card.dart';
import 'package:gastos_app/widgets/feature_card.dart';
import 'package:gastos_app/widgets/primary_action_button.dart';
import 'package:hive_flutter/hive_flutter.dart';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final Timer _timer;
  int currentIndex = 1;

  final List<Map<String, dynamic>> features = [
    {
      'heading': 'SMS Parsing',
      'description':
      'We automatically categorize your expenses directly from transaction texts.',
      'icon': Icons.sms,
    },
    {
      'heading': 'Local Storage',
      'description':
      'Your financial data stays on your device and is never sent to a server.',
      'icon': Icons.shield,
    },
    {
      'heading': 'Smart Limits',
      'description':
      'Get predictions on future spending based on your past behavior.',
      'icon': Icons.trending_up,
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      setState(() {
        currentIndex = (currentIndex + 1) % features.length;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feature = features[currentIndex];
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.account_balance_wallet,
                          color: theme.colorScheme.primary,
                          size: 32,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Gastos',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const HeroIconCard(icon: Icons.savings),
                    const SizedBox(height: 20),

                    Text(
                      'Master Your Money',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'We parse your SMS and bank statements to predict spending limits and categorize expenses automatically.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.9,
                      height: 140,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 1000),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) {
                          final inAnimation = Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(animation);

                          final outAnimation = Tween<Offset>(
                            begin: Offset.zero,
                            end: const Offset(-1, 0),
                          ).animate(animation);

                          return SlideTransition(
                            position: animation.status ==
                                AnimationStatus.reverse
                                ? outAnimation
                                : inAnimation,
                            child: child,
                          );
                        },
                        child: FeatureCard(
                          key: ValueKey(currentIndex),
                          heading: feature['heading'],
                          description: feature['description'],
                          icon: feature['icon'],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    const DisclaimerCard(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            PrimaryActionButton(
              label: 'I Accept & Continue',
              onPressed: () async {
                final settingsBox = Hive.box('settings');
                await settingsBox.put('hasSeenOnboarding', true);
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const MainShell(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
