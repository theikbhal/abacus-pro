import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/user_provider.dart';
import '../../../services/share_service.dart';

class MultiplayerScreen extends StatefulWidget {
  const MultiplayerScreen({super.key});

  @override
  State<MultiplayerScreen> createState() => _MultiplayerScreenState();
}

class _MultiplayerScreenState extends State<MultiplayerScreen> {
  bool _isSearching = false;
  bool _inGame = false;
  int _myScore = 0;
  int _opponentScore = 0;
  int _timeLeft = 60;
  Timer? _timer;
  int _currentProblem = 0;
  final _problems = <Map<String, int>>[];
  int? _selectedAnswer;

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
    for (int i = 0; i < 15; i++) {
      final a = (DateTime.now().millisecondsSinceEpoch % 50) + 10;
      final b = (DateTime.now().millisecondsSinceEpoch ~/ (i + 1) % 50) + 1;
      _problems.add({'a': a, 'b': b, 'answer': a + b});
    }
  }

  void _startSearching() {
    setState(() => _isSearching = true);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _inGame = true;
          _myScore = 0;
          _opponentScore = 0;
          _timeLeft = 60;
          _currentProblem = 0;
        });
        _startGame();
      }
    });
  }

  void _startGame() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft <= 1) {
        t.cancel();
        _endGame();
      } else {
        setState(() {
          _timeLeft--;
          if (_timeLeft % 5 == 0) _opponentScore++;
        });
      }
    });
  }

  void _submitAnswer() {
    if (_selectedAnswer == null) return;
    if (_selectedAnswer == _problems[_currentProblem]['answer']) {
      setState(() => _myScore++);
      context.read<UserProvider>().addXp(5);
    }
    setState(() {
      _currentProblem++;
      _selectedAnswer = null;
    });
  }

  void _endGame() {
    setState(() => _inGame = false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _buildResultDialog(),
    );
  }

  Widget _buildResultDialog() {
    final won = _myScore > _opponentScore;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(won ? Icons.emoji_events_rounded : Icons.sentiment_neutral_rounded,
              size: 64, color: won ? AppColors.gold : AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(won ? 'Victory!' : 'Good Effort!', style: AppTextStyles.headlineLarge.copyWith(color: Colors.white)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  Text('$_myScore', style: AppTextStyles.displaySmall.copyWith(color: AppColors.accent)),
                  Text('You', style: AppTextStyles.labelSmall),
                ],
              ),
              const Text('VS', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
              Column(
                children: [
                  Text('$_opponentScore', style: AppTextStyles.displaySmall.copyWith(color: AppColors.secondary)),
                  Text('Opponent', style: AppTextStyles.labelSmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              ShareService().shareMultiplayerResult(
                won: won,
                opponent: 'Player 2',
                myScore: _myScore,
                opponentScore: _opponentScore,
              );
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: const Center(
                child: Text('Share Result', style: TextStyle(color: AppColors.primaryLight)),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            setState(() {});
          },
          child: const Text('Back to Lobby'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradientBackground),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Multiplayer Battle')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: _inGame ? _buildGame() : _isSearching ? _buildSearching() : _buildLobby(),
          ),
        ),
      ),
    );
  }

  Widget _buildLobby() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.gradientSunset,
              boxShadow: [BoxShadow(color: AppColors.secondary.withValues(alpha: 0.3), blurRadius: 30)],
            ),
            child: const Icon(Icons.people_rounded, size: 60, color: Colors.white),
          ),
          const SizedBox(height: 32),
          Text('Battle Mode', style: AppTextStyles.displaySmall.copyWith(color: Colors.white)),
          const SizedBox(height: 12),
          Text(
            'Compete in real-time against other players\nFirst to solve wins!',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge,
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: _startSearching,
            child: Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: AppColors.gradientSunset,
                boxShadow: [BoxShadow(color: AppColors.secondary.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
              ),
              child: Center(
                child: Text('Find Opponent', style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.people_outline_rounded, color: AppColors.textSecondary, size: 16),
                const SizedBox(width: 8),
                Text('42 players online', style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearching() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 4,
            ),
          ),
          const SizedBox(height: 32),
          Text('Finding Opponent...', style: AppTextStyles.headlineMedium.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          Text('This should only take a moment', style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildGame() {
    if (_currentProblem >= _problems.length) return const SizedBox();
    final problem = _problems[_currentProblem];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildPlayerScore('You', _myScore, AppColors.accent),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _timeLeft <= 10 ? AppColors.error.withValues(alpha: 0.2) : AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('${_timeLeft ~/ 60}:${(_timeLeft % 60).toString().padLeft(2, '0')}',
                  style: AppTextStyles.titleLarge.copyWith(color: _timeLeft <= 10 ? AppColors.error : Colors.white)),
            ),
            _buildPlayerScore('Opponent', _opponentScore, AppColors.secondary),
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
                '${problem['a']} + ${problem['b']}',
                style: AppTextStyles.displayMedium.copyWith(color: Colors.white, fontSize: 42),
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
                        border: Border.all(color: isSelected ? AppColors.primaryLight : Colors.transparent),
                      ),
                      child: Center(
                        child: Text('${options[i]}', style: AppTextStyles.headlineMedium.copyWith(
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        )),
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
              gradient: _selectedAnswer != null ? AppColors.gradientSunset : LinearGradient(
                colors: [AppColors.textHint.withValues(alpha: 0.3), AppColors.textHint.withValues(alpha: 0.3)],
              ),
            ),
            child: Center(child: Text('Submit', style: AppTextStyles.titleLarge.copyWith(color: Colors.white))),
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
    return opts.toList()..shuffle();
  }

  Widget _buildPlayerScore(String label, int score, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text('$score', style: AppTextStyles.headlineLarge.copyWith(color: color, fontSize: 28)),
          Text(label, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }
}
