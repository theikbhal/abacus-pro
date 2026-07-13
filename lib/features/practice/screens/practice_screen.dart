import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/abacus_widget.dart';
import '../../../providers/user_provider.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int _score = 0;
  int _total = 0;
  int _currentA = 0;
  int _currentB = 0;
  int _selectedAnswer = 0;
  int _timeLeft = 60;
  Timer? _timer;
  bool _isPlaying = false;
  bool _showResult = false;
  String _operator = '+';

  @override
  void initState() {
    super.initState();
    _generateProblem();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _generateProblem() {
    setState(() {
      _currentA = (DateTime.now().millisecondsSinceEpoch % 90) + 10;
      _currentB = (DateTime.now().millisecondsSinceEpoch ~/ 10 % 90) + 1;
      _selectedAnswer = 0;
    });
  }

  int get _correctAnswer => _operator == '+' ? _currentA + _currentB : _currentA - _currentB;

  void _startGame() {
    setState(() {
      _isPlaying = true;
      _score = 0;
      _total = 0;
      _timeLeft = 60;
      _showResult = false;
    });
    _generateProblem();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft <= 1) {
        t.cancel();
        setState(() => _showResult = true);
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _submitAnswer() {
    if (_selectedAnswer == _correctAnswer) {
      setState(() => _score++);
      context.read<UserProvider>().addXp(10);
    }
    setState(() => _total++);
    _generateProblem();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradientBackground),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildHeader(),
              const SizedBox(height: 24),
              if (!_isPlaying && !_showResult) _buildStartScreen(),
              if (_isPlaying) _buildGameScreen(),
              if (_showResult) _buildResultScreen(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(Icons.speed_rounded, color: AppColors.accent, size: 28),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Speed Drill', style: AppTextStyles.headlineMedium.copyWith(color: Colors.white)),
            Text('60 seconds. How many can you solve?', style: AppTextStyles.bodyMedium),
          ],
        ),
      ],
    );
  }

  Widget _buildStartScreen() {
    return Column(
      children: [
        const SizedBox(height: 40),
        AbacusWidget(
          height: 180,
          numberOfRods: 4,
          interactive: false,
          initialValues: [0, 0, 0, 0],
        ),
        const SizedBox(height: 40),
        Text(
          'Addition & Subtraction',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          'Solve as many problems as you can in 60 seconds.\nUse the abacus on screen to help you calculate.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyLarge,
        ),
        const SizedBox(height: 32),
        _buildModeSelector(),
        const SizedBox(height: 32),
        GestureDetector(
          onTap: _startGame,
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                  const SizedBox(width: 8),
                  Text(
                    'Start Practice',
                    style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModeSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ModeChip(label: 'Addition', selected: _operator == '+', onTap: () => setState(() => _operator = '+')),
        const SizedBox(width: 12),
        _ModeChip(label: 'Subtraction', selected: _operator == '-', onTap: () => setState(() => _operator = '-')),
      ],
    );
  }

  Widget _buildGameScreen() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStatBox('Score', '$_score', AppColors.accent),
            _buildTimerBox(),
            _buildStatBox('Total', '$_total', AppColors.info),
          ],
        ),
        const SizedBox(height: 24),
        AbacusWidget(
          height: 180,
          numberOfRods: 4,
          interactive: true,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(
                '$_currentA ${_operator == '+' ? '+' : '-'} $_currentB',
                style: AppTextStyles.displayMedium.copyWith(
                  color: Colors.white,
                  fontSize: 40,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildNumberPad(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _selectedAnswer > 0 ? _submitAnswer : null,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: _selectedAnswer > 0
                        ? AppColors.gradientPrimary
                        : LinearGradient(
                            colors: [AppColors.textHint.withValues(alpha: 0.3), AppColors.textHint.withValues(alpha: 0.3)],
                          ),
                  ),
                  child: Center(
                    child: Text(
                      'Submit Answer',
                      style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNumberPad() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(10, (i) {
        final number = i;
        final isSelected = _selectedAnswer == number;
        return GestureDetector(
          onTap: () => setState(() => _selectedAnswer = number),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? AppColors.primary : AppColors.surfaceLight,
              border: Border.all(
                color: isSelected ? AppColors.primaryLight : AppColors.textHint.withValues(alpha: 0.2),
              ),
            ),
            child: Center(
              child: Text(
                '$i',
                style: AppTextStyles.titleLarge.copyWith(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(value, style: AppTextStyles.headlineLarge.copyWith(color: color, fontSize: 24)),
          Text(label, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }

  Widget _buildTimerBox() {
    final isUrgent = _timeLeft <= 10;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: isUrgent ? AppColors.error.withValues(alpha: 0.1) : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUrgent ? AppColors.error.withValues(alpha: 0.3) : Colors.transparent,
        ),
      ),
      child: Column(
        children: [
          Text(
            '$_timeLeft',
            style: AppTextStyles.headlineLarge.copyWith(
              color: isUrgent ? AppColors.error : AppColors.textPrimary,
              fontSize: 24,
            ),
          ),
          Text('Seconds', style: AppTextStyles.labelSmall.copyWith(color: isUrgent ? AppColors.error : null)),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    final accuracy = _total > 0 ? (_score / _total * 100).toStringAsFixed(0) : '0';
    return Column(
      children: [
        const SizedBox(height: 40),
        Icon(
          _score > _total / 2 ? Icons.emoji_events_rounded : Icons.trending_up_rounded,
          size: 80,
          color: _score > _total / 2 ? AppColors.gold : AppColors.accent,
        ),
        const SizedBox(height: 24),
        Text(
          _score > _total / 2 ? 'Great Job!' : 'Keep Practicing!',
          style: AppTextStyles.displaySmall.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _ResultStat(label: 'Score', value: '$_score/$_total', color: AppColors.accent),
            _ResultStat(label: 'Accuracy', value: '$accuracy%', color: AppColors.info),
            _ResultStat(label: 'XP Earned', value: '+${_score * 10}', color: AppColors.xpPurple),
          ],
        ),
        const SizedBox(height: 32),
        GestureDetector(
          onTap: _startGame,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: AppColors.gradientPrimary,
            ),
            child: Center(
              child: Text(
                'Play Again',
                style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back to Home', style: TextStyle(color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? AppColors.primary : AppColors.card,
          border: Border.all(
            color: selected ? AppColors.primaryLight : AppColors.textHint.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ResultStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: AppTextStyles.headlineMedium.copyWith(color: color)),
        Text(label, style: AppTextStyles.labelSmall),
      ],
    );
  }
}
