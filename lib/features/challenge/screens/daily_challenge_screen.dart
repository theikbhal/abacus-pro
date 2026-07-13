import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/challenge_model.dart';
import '../../../providers/user_provider.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen>
    with SingleTickerProviderStateMixin {
  int _currentQuestion = 0;
  int _score = 0;
  int _timeLeft = 120;
  Timer? _timer;
  bool _isPlaying = false;
  bool _showResult = false;
  int? _selectedAnswer;
  final List<ChallengeQuestion> _questions = [];
  late AnimationController _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _generateQuestions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseAnim.dispose();
    super.dispose();
  }

  void _generateQuestions() {
    _questions.clear();
    for (int i = 0; i < 10; i++) {
      _questions.add(ChallengeQuestion.generate(maxDigits: i < 5 ? 1 : 2));
    }
  }

  void _startChallenge() {
    setState(() {
      _isPlaying = true;
      _currentQuestion = 0;
      _score = 0;
      _showResult = false;
      _selectedAnswer = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft <= 1 || _currentQuestion >= _questions.length) {
        t.cancel();
        _finishChallenge();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _submitAnswer() {
    if (_selectedAnswer == null || _currentQuestion >= _questions.length) return;
    if (_selectedAnswer == _questions[_currentQuestion].answer) {
      setState(() => _score++);
    }
    setState(() {
      _currentQuestion++;
      _selectedAnswer = null;
    });
  }

  void _finishChallenge() {
    setState(() => _showResult = true);
    context.read<UserProvider>().addXp(_score * 20);
    context.read<UserProvider>().addGems(_score);
    if (_score == _questions.length) {
      context.read<UserProvider>().addXp(200);
    }
    context.read<UserProvider>().incrementStreak();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradientBackground),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Daily Challenge')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: _showResult ? _buildResult() : _isPlaying ? _buildGame() : _buildStart(),
          ),
        ),
      ),
    );
  }

  Widget _buildStart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, child) => Transform.scale(
              scale: 1 + _pulseAnim.value * 0.05,
              child: child,
            ),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.gradientSunset,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(Icons.bolt_rounded, size: 60, color: Colors.white),
            ),
          ),
          const SizedBox(height: 32),
          Text('Daily Challenge', style: AppTextStyles.displaySmall.copyWith(color: Colors.white)),
          const SizedBox(height: 12),
          Text(
            '10 questions in 2 minutes\nTest your speed and accuracy!',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.xpPurple.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome_rounded, color: AppColors.xpPurple, size: 16),
                const SizedBox(width: 6),
                Text('Reward: Up to 400 XP + Gems', style: AppTextStyles.xpText),
              ],
            ),
          ),
          const SizedBox(height: 40),
          GestureDetector(
            onTap: _startChallenge,
            child: Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: AppColors.gradientSunset,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text('Start Challenge', style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGame() {
    if (_currentQuestion >= _questions.length) return const SizedBox();
    final question = _questions[_currentQuestion];
    final progress = _currentQuestion / _questions.length;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.surfaceLight,
                  valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                  minHeight: 6,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${_currentQuestion + 1}/${_questions.length}',
              style: AppTextStyles.titleLarge.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Score: $_score', style: AppTextStyles.titleMedium.copyWith(color: AppColors.accent)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _timeLeft <= 30 ? AppColors.error.withValues(alpha: 0.2) : AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_timeLeft ~/ 60}:${(_timeLeft % 60).toString().padLeft(2, '0')}',
                style: AppTextStyles.titleLarge.copyWith(
                  color: _timeLeft <= 30 ? AppColors.error : Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Text(
                question.displayText,
                style: AppTextStyles.displayMedium.copyWith(color: Colors.white, fontSize: 42),
              ),
              const SizedBox(height: 24),
              ...List.generate(2, (row) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: List.generate(2, (col) {
                      final index = row * 2 + col;
                      if (index >= question.options.length) return const Spacer();
                      final opt = question.options[index];
                      final isSelected = _selectedAnswer == opt;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: col > 0 ? 12 : 0),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedAnswer = opt),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: isSelected ? AppColors.primary : AppColors.surfaceLight,
                                border: Border.all(
                                  color: isSelected ? AppColors.primaryLight : AppColors.textHint.withValues(alpha: 0.15),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '$opt',
                                  style: AppTextStyles.headlineLarge.copyWith(
                                    color: isSelected ? Colors.white : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: _selectedAnswer != null ? _submitAnswer : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: _selectedAnswer != null
                  ? AppColors.gradientPrimary
                  : LinearGradient(
                      colors: [AppColors.textHint.withValues(alpha: 0.3), AppColors.textHint.withValues(alpha: 0.3)],
                    ),
            ),
            child: Center(
              child: Text(
                _currentQuestion < _questions.length - 1 ? 'Next' : 'Finish',
                style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final perfect = _score == _questions.length;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            perfect ? Icons.emoji_events_rounded : Icons.trending_up_rounded,
            size: 100,
            color: perfect ? AppColors.gold : AppColors.accent,
          ),
          const SizedBox(height: 24),
          Text(
            perfect ? 'Perfect Score!' : 'Challenge Complete!',
            style: AppTextStyles.displaySmall.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildResultItem('$_score/${_questions.length}', 'Score', AppColors.accent),
              _buildResultItem('${(_score / _questions.length * 100).toStringAsFixed(0)}%', 'Accuracy', AppColors.info),
              _buildResultItem('+${_score * 20}', 'XP', AppColors.xpPurple),
              _buildResultItem('+$_score', 'Gems', AppColors.gold),
            ],
          ),
          if (perfect) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.auto_awesome_rounded, color: AppColors.gold),
                  SizedBox(width: 8),
                  Text('Bonus: +200 XP', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 40),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: AppColors.gradientPrimary,
              ),
              child: Center(
                child: Text('Back to Home', style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultItem(String value, String label, Color color) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.headlineMedium.copyWith(color: color)),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}
