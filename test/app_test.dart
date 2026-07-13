import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:abacus_pro/app.dart';
import 'package:abacus_pro/services/storage_service.dart';
import 'package:abacus_pro/providers/user_provider.dart';
import 'package:abacus_pro/models/user_model.dart';
import 'package:abacus_pro/core/theme/app_colors.dart';
import 'package:abacus_pro/core/theme/app_text_styles.dart';
import 'package:abacus_pro/core/widgets/abacus_widget.dart';
import 'package:abacus_pro/features/home/screens/home_screen.dart';
import 'package:abacus_pro/features/home/widgets/level_card.dart';
import 'package:abacus_pro/features/home/widgets/daily_streak_card.dart';
import 'package:abacus_pro/features/home/widgets/stats_card.dart';
import 'package:abacus_pro/features/onboarding/screens/onboarding_screen.dart';
import 'package:abacus_pro/features/onboarding/widgets/onboarding_page.dart';
import 'package:abacus_pro/features/onboarding/widgets/onboarding_indicator.dart';
import 'package:abacus_pro/features/learn/screens/learn_screen.dart';
import 'package:abacus_pro/features/learn/widgets/lesson_card.dart';
import 'package:abacus_pro/features/practice/screens/practice_screen.dart';
import 'package:abacus_pro/features/challenge/screens/daily_challenge_screen.dart';
import 'package:abacus_pro/features/challenge/widgets/challenge_card.dart';
import 'package:abacus_pro/features/profile/screens/profile_screen.dart';
import 'package:abacus_pro/features/share/screens/share_screen.dart';

Future<Widget> createTestApp({bool onboardingComplete = false, UserModel? customUser}) async {
  final Map<String, Object> prefs = {
    'onboarding_complete': onboardingComplete,
  };
  if (customUser != null) {
    prefs['user_data'] = jsonEncode(customUser.toJson());
  }
  SharedPreferences.setMockInitialValues(prefs);

  final storage = StorageService();
  await storage.init();

  final userProvider = UserProvider(storage);
  if (customUser != null) {
    await userProvider.updateUser(customUser);
  }

  return MultiProvider(
    providers: [
      Provider<StorageService>.value(value: storage),
      ChangeNotifierProvider<UserProvider>.value(value: userProvider),
    ],
    child: const MaterialApp(
      home: AbacusProApp(),
    ),
  );
}

Future<Widget> wrapWithProviders(Widget child, {UserModel? customUser}) async {
  final Map<String, Object> prefs = {
    'onboarding_complete': true,
  };
  if (customUser != null) {
    prefs['user_data'] = jsonEncode(customUser.toJson());
  }
  SharedPreferences.setMockInitialValues(prefs);

  final storage = StorageService();
  await storage.init();

  final userProvider = UserProvider(storage);
  if (customUser != null) {
    await userProvider.updateUser(customUser);
  }

  return MultiProvider(
    providers: [
      Provider<StorageService>.value(value: storage),
      ChangeNotifierProvider<UserProvider>.value(value: userProvider),
    ],
    child: MaterialApp(
      home: child,
    ),
  );
}

final testUser = UserModel(
  id: 'test_1',
  name: 'TestUser',
  email: 'test@test.com',
  xp: 2500,
  level: 3,
  streak: 5,
  highestStreak: 10,
  gems: 100,
  achievements: ['first_lesson', 'streak_7'],
  accuracy: 0.85,
  problemsSolved: 150,
  totalTimeSpent: 45,
);

void main() {
  group('1. App Launch & Onboarding', () {
    testWidgets('TC1: App shows onboarding on fresh install',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 3120);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final app = await createTestApp(onboardingComplete: false);
      await tester.pumpWidget(app);
      await tester.pump();

      expect(find.text('Skip'), findsOneWidget);
      expect(find.byType(OnboardingIndicator), findsOneWidget);
    });

    testWidgets('TC2: Onboarding swipes to next page', (tester) async {
      tester.view.physicalSize = const Size(1440, 3120);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final app = await createTestApp(onboardingComplete: false);
      await tester.pumpWidget(app);
      await tester.pump();

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pump();

      expect(find.textContaining('Learn Through'), findsOneWidget);
    });

    testWidgets('TC3: Skip button navigates to Home', (tester) async {
      tester.view.physicalSize = const Size(1440, 3120);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final app = await createTestApp(onboardingComplete: false);
      await tester.pumpWidget(app);
      await tester.pump();

      await tester.tap(find.text('Skip'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('TC4: Onboarding complete navigates to Home', (tester) async {
      final app = await createTestApp(onboardingComplete: true);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);
    });
  });

  group('2. Home Screen', () {
    testWidgets('TC5: Home screen shows user stats correctly',
        (tester) async {
      final app = await createTestApp(
        onboardingComplete: true,
        customUser: testUser,
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('TestUser'), findsOneWidget);
      expect(find.text('Level 3'), findsOneWidget);
      expect(find.text('2500 / 3000 XP'), findsOneWidget);
      expect(find.text('150'), findsAtLeast(1));
      expect(find.text('45'), findsOneWidget);
    });

    testWidgets('TC6: Daily streak card displays streak count',
        (tester) async {
      final widget = await wrapWithProviders(DailyStreakCard(streak: 5));
      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(find.text('5'), findsOneWidget);
      expect(find.text('day streak'), findsOneWidget);
      expect(find.text('XP/day'), findsOneWidget);
    });

    testWidgets('TC7: Level card displays correct progress', (tester) async {
      final widget = await wrapWithProviders(LevelCard(user: testUser));
      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(find.text('Level 3'), findsOneWidget);
      expect(find.text('2500 / 3000 XP'), findsOneWidget);
      expect(find.text('150'), findsOneWidget);
      expect(find.text('45'), findsOneWidget);
    });

    testWidgets('TC8: Stats card shows today progress', (tester) async {
      final widget = await wrapWithProviders(StatsCard(user: testUser));
      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(find.text('150'), findsOneWidget);
      expect(find.text('Accuracy'), findsOneWidget);
      expect(find.text('Problems'), findsOneWidget);
    });
  });

  group('3. Feature Screens', () {
    testWidgets('TC9: Practice screen shows start state', (tester) async {
      final widget = await wrapWithProviders(
        const PracticeScreen(),
        customUser: testUser,
      );
      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(find.text('Speed Drill'), findsOneWidget);
      expect(find.text('Start Practice'), findsOneWidget);
      expect(find.byType(AbacusWidget), findsOneWidget);
    });

    testWidgets('TC10: Profile screen shows user info and settings',
        (tester) async {
      final widget = await wrapWithProviders(
        Scaffold(body: ProfileScreen()),
        customUser: testUser,
      );
      await tester.pumpWidget(widget);
      await tester.pump();

      expect(find.text('TestUser'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Achievements'), findsOneWidget);
    });
  });

  group('4. Share & Social', () {
    testWidgets('TC11: Share screen has referral and certificate sections',
        (tester) async {
      final widget = await wrapWithProviders(
        const ShareScreen(),
        customUser: testUser,
      );
      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      expect(find.text('Share & Invite'), findsOneWidget);
      expect(find.text('Share Your Progress'), findsOneWidget);
      expect(find.text('Certificates'), findsOneWidget);
    });
  });

  group('5. Daily Challenge', () {
    testWidgets('TC12: Daily challenge shows start screen', (tester) async {
      final widget = await wrapWithProviders(
        Scaffold(body: DailyChallengeScreen()),
        customUser: testUser,
      );
      await tester.pumpWidget(widget);
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Daily Challenge'), findsAtLeast(1));
      expect(find.text('Start Challenge'), findsOneWidget);
    });
  });

  group('6. Theme & Visuals', () {
    testWidgets('TC13: Theme colors are applied correctly', (tester) async {
      final widget = await wrapWithProviders(
        Material(
          child: SizedBox(
            width: 100,
            height: 100,
            child: Center(
              child: Text('Test', style: AppTextStyles.headlineLarge),
            ),
          ),
        ),
      );
      await tester.pumpWidget(widget);

      final text = tester.widget<Text>(find.text('Test'));
      expect(text.style?.color, AppColors.textPrimary);
      expect(text.style?.fontWeight, FontWeight.w700);
    });
  });
}
