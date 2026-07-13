import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/user_provider.dart';

class SpeedDrillScreen extends StatefulWidget {
  const SpeedDrillScreen({super.key});

  @override
  State<SpeedDrillScreen> createState() => _SpeedDrillScreenState();
}

class _SpeedDrillScreenState extends State<SpeedDrillScreen> {
  int _currentIndex = 0;
  int _score = 0;
  int _timeLeft = 30;
  Timer? _timer;
  bool _isPlaying = false;
  bool _showResult = false;
  final List<Map<String, int>> _problems = [];
  int? _selectedAnswer;
  final Map<int, bool> _results = {};

  @override
  void initState() {
    super.initState();
    _generateProblems();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _generateProblems() {
    _problems.clear();
    for (int i = 0; i < 20; i++) {
      final a = (DateTime.now().millisecondsSinceEpoch % (9 * (i + 1))) + 1;
      final b = (DateTime.now().millisecondsSinceEpoch ~/ (i + 1) % (9 * (i % 3 + 1))) + 1;
      _problems.add({'a': a, 'b': b, 'answer': a + b});
    }
  }

  void _startGame() {
    setState(() {
      _isPlaying = true;
      _currentIndex = 0;
      _score = 0;
      _timeLeft = 30;
      _showResult = false;
      _results.clear();
      _selectedAnswer = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft <= 1 || _currentIndex >= _problems.length) {
        t.cancel();
        setState(() => _showResult = true);
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  void _submitAnswer() {
    if (_selectedAnswer == null || _currentIndex >= _problems.length) return;
    final isCorrect = _selectedAnswer == _problems[_currentIndex]['answer'];
    _results[_currentIndex] = isCorrect;
    if (isCorrect) {
      _score++;
      context.read<UserProvider>().addXp(5);
    }
    setState(() {
      _currentIndex++;
      _selectedAnswer = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradientBackground),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Speed Drill')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: _isPlaying && !_showResult
                ? _buildGame()
                : _showResult
                    ? _buildResult()
                    : _buildStart(),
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
          const Icon(Icons.speed_rounded, size: 80, color: AppColors.accent),
          const SizedBox(height: 24),
          Text('30-Second Speed Drill', style: AppTextStyles.headlineLarge.copyWith(color: Colors.white)),
          const SizedBox(height: 12),
          Text('Solve as many as you can!', style: AppTextStyles.bodyLarge),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _startGame,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGame() {
    final problem = _problems[_currentIndex];
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${_currentIndex + 1}/${_problems.length}',
                style: AppTextStyles.titleLarge.copyWith(color: AppColors.textSecondary)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _timeLeft <= 10 ? AppColors.error.withValues(alpha: 0.2) : AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('$_timeLeft', style: AppTextStyles.headlineMedium.copyWith(
                color: _timeLeft <= 10 ? AppColors.error : Colors.white,
              )),
            ),
            Text('Score: $_score', style: AppTextStyles.titleLarge.copyWith(color: AppColors.accent)),
          ],
        ),
        const SizedBox(height: 48),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Text(
                '${problem['a']} + ${problem['b']}',
                style: AppTextStyles.displayMedium.copyWith(color: Colors.white, fontSize: 48),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: List.generate(4, (i) {
                  final options = _getOptions(problem);
                  final isSelected = _selectedAnswer == options[i];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedAnswer = options[i]),
                    child: Container(
                      width: 70,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: isSelected ? AppColors.primary : AppColors.surfaceLight,
                        border: Border.all(
                          color: isSelected ? AppColors.primaryLight : Colors.transparent,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${options[i]}',
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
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
              gradient: _selectedAnswer != null ? AppColors.gradientPrimary : LinearGradient(
                colors: [AppColors.textHint.withValues(alpha: 0.3), AppColors.textHint.withValues(alpha: 0.3)],
              ),
            ),
            child: Center(
              child: Text('Submit', style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  List<int> _getOptions(Map<String, int> problem) {
    final answer = problem['answer']!;
    final opts = <int>{answer};
    while (opts.length < 4) {
      opts.add(answer + (DateTime.now().millisecondsSinceEpoch % 21 - 10));
    }
    final list = opts.toList()..shuffle();
    return list;
  }

  Widget _buildResult() {
    final accuracy = _problems.isNotEmpty ? (_score / _problems.length * 100).toStringAsFixed(0) : '0';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.emoji_events_rounded, size: 80, color: _score > 5 ? AppColors.gold : AppColors.textSecondary),
          const SizedBox(height: 24),
          Text('$_score/${_problems.length}', style: AppTextStyles.displaySmall.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          Text('$accuracy% Accuracy', style: AppTextStyles.bodyLarge),
          const SizedBox(height: 8),
          Text('+${_score * 5} XP', style: AppTextStyles.headlineMedium.copyWith(color: AppColors.xpPurple)),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _startGame, child: const Text('Try Again')),
        ],
      ),
    );
  }
}
