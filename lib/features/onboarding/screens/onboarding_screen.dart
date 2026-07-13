import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../services/storage_service.dart';
import '../../home/screens/home_screen.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/onboarding_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _pages = [
    OnboardingPage(
      icon: '🧮',
      title: 'Master Abacus\n10x Faster',
      description: 'The most advanced abacus learning app. Train your brain to calculate at lightning speed.',
      accentColor: AppColors.primary,
      bulletPoints: [
        'Interactive 3D abacus with realistic bead physics',
        'AI-powered lessons that adapt to your skill level',
        'Proven method used by top schools worldwide',
      ],
    ),
    OnboardingPage(
      icon: '🎮',
      title: 'Learn Through\nPlay',
      description: 'Gamified lessons, daily challenges, and multiplayer battles make learning addictive.',
      accentColor: AppColors.secondary,
      bulletPoints: [
        'Daily challenges with streak rewards',
        'Real-time multiplayer abacus battles',
        '50+ achievements and collectible badges',
      ],
    ),
    OnboardingPage(
      icon: '🧠',
      title: 'Train Your\nBrain',
      description: 'Develop mental math skills that last a lifetime. Think faster than a calculator.',
      accentColor: AppColors.accent,
      bulletPoints: [
        'Flash Anzan for mental visualization',
        'Speed drills to build instant recall',
        'Progress tracking with detailed analytics',
      ],
    ),
    OnboardingPage(
      icon: '🚀',
      title: 'Share &\nCompete',
      description: 'Share your progress, compete with friends, and earn certificates.',
      accentColor: AppColors.gold,
      bulletPoints: [
        'Share certificates and achievements on social media',
        'Invite friends with referral rewards',
        'Export your progress anytime, anywhere',
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    final storage = context.read<StorageService>();
    await storage.setOnboardingComplete(true);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.gradientBackground,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildSkipButton(),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  itemCount: _pages.length,
                  itemBuilder: (_, i) => _pages[i],
                ),
              ),
              _buildBottomSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkipButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 80),
          Text(
            'Abacus Pro',
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          GestureDetector(
            onTap: _completeOnboarding,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.textHint.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                'Skip',
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.textHint,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      child: Column(
        children: [
          OnboardingIndicator(
            currentPage: _currentPage,
            totalPages: _pages.length,
          ),
          const SizedBox(height: 32),
          _buildActionButton(),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    final isLastPage = _currentPage == _pages.length - 1;
    return GestureDetector(
      onTap: _nextPage,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isLastPage ? AppColors.gradientSunset : AppColors.gradientPrimary,
          boxShadow: [
            BoxShadow(
              color: (isLastPage ? AppColors.secondary : AppColors.primary)
                  .withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isLastPage ? 'Start Your Journey' : 'Next',
                style: AppTextStyles.titleLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isLastPage ? Icons.rocket_launch : Icons.arrow_forward,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
