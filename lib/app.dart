import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'services/storage_service.dart';

class AbacusProApp extends StatelessWidget {
  const AbacusProApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = context.read<StorageService>();

    return MaterialApp(
      title: 'Abacus Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: storage.isOnboardingComplete()
          ? const HomeScreen()
          : const OnboardingScreen(),
    );
  }
}
