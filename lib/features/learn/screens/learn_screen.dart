import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/abacus_widget.dart';
import '../../../providers/user_provider.dart';
import '../widgets/lesson_card.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.gradientBackground,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'Learning Path',
                style: AppTextStyles.headlineLarge.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Master abacus step by step',
                style: AppTextStyles.bodyLarge,
              ),
              const SizedBox(height: 24),
              _buildLevels(user),
              const SizedBox(height: 24),
              _buildCurrentLesson(context, user),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevels(user) {
    final levels = [
      {'name': 'Beginner', 'icon': '🌱', 'color': AppColors.accent, 'progress': 0.8},
      {'name': 'Intermediate', 'icon': '🔥', 'color': AppColors.streakOrange, 'progress': 0.4},
      {'name': 'Advanced', 'icon': '⚡', 'color': AppColors.secondary, 'progress': 0.15},
      {'name': 'Expert', 'icon': '👑', 'color': AppColors.xpPurple, 'progress': 0.0},
    ];

    return Row(
      children: List.generate(levels.length, (i) {
        final level = levels[i];
        return Expanded(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: EdgeInsets.only(left: i > 0 ? 8 : 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (level['color'] as Color).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: (level['color'] as Color).withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(level['icon'] as String, style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 6),
                  Text(
                    level['name'] as String,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: level['progress'] as double,
                      backgroundColor: (level['color'] as Color).withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(level['color'] as Color),
                      minHeight: 4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCurrentLesson(BuildContext context, user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Continue Learning',
          style: AppTextStyles.titleLarge.copyWith(
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        LessonCard(
          title: 'Bead Basics',
          description: 'Learn to identify and move earth and heaven beads',
          lessonNumber: 1,
          progress: 0.6,
          xpReward: 100,
          onTap: () => _startLesson(context, 1),
        ),
        const SizedBox(height: 12),
        LessonCard(
          title: 'Number Representation',
          description: 'Set numbers 1-99 on the abacus',
          lessonNumber: 2,
          progress: 0.3,
          xpReward: 150,
          onTap: () => _startLesson(context, 2),
        ),
        const SizedBox(height: 12),
        LessonCard(
          title: 'Direct Addition',
          description: 'Add numbers using direct bead movements',
          lessonNumber: 3,
          progress: 0.0,
          xpReward: 200,
          locked: true,
          onTap: () => _startLesson(context, 3),
        ),
        const SizedBox(height: 12),
        LessonCard(
          title: 'Direct Subtraction',
          description: 'Subtract numbers using direct bead movements',
          lessonNumber: 4,
          progress: 0.0,
          xpReward: 200,
          locked: true,
          onTap: () => _startLesson(context, 4),
        ),
        const SizedBox(height: 12),
        LessonCard(
          title: 'Small Friend Formula',
          description: 'Master the small friend combinations',
          lessonNumber: 5,
          progress: 0.0,
          xpReward: 300,
          locked: true,
          onTap: () => _startLesson(context, 5),
        ),
      ],
    );
  }

  void _startLesson(BuildContext context, int lessonId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LessonScreen(lessonId: lessonId),
      ),
    );
  }
}

class LessonScreen extends StatefulWidget {
  final int lessonId;

  const LessonScreen({super.key, required this.lessonId});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _currentStep = 0;

  final _lessons = {
    1: {
      'title': 'Bead Basics',
      'steps': [
        {'instruction': 'This is the abacus. It has rods with beads.', 'action': 'intro'},
        {'instruction': 'Earth beads (bottom) = 1 each. Tap to move them up.', 'action': 'touch_earth'},
        {'instruction': 'Heaven bead (top) = 5. Tap to move it down.', 'action': 'touch_heaven'},
        {'instruction': 'Each rod represents a place value (ones, tens, etc.)', 'action': 'intro'},
        {'instruction': 'Tap the rod on the right (ones place) to set the number 3.', 'action': 'set_3'},
        {'instruction': 'Great! Now try setting the number 7.', 'action': 'set_7'},
      ],
    },
    2: {
      'title': 'Number Representation',
      'steps': [
        {'instruction': 'Numbers 1-4 use earth beads only.', 'action': 'intro'},
        {'instruction': 'Set the number 5 using the heaven bead.', 'action': 'set_5'},
        {'instruction': 'Set the number 6 (heaven + 1 earth).', 'action': 'set_6'},
        {'instruction': 'Set the number 9 to see all beads on one rod.', 'action': 'set_9'},
        {'instruction': 'Now try the number 24 (2 on tens, 4 on ones).', 'action': 'set_24'},
        {'instruction': 'Excellent! You can represent 0-99.', 'action': 'complete'},
      ],
    },
  };

  @override
  Widget build(BuildContext context) {
    final lesson = _lessons[widget.lessonId]!;
    final steps = lesson['steps'] as List;
    final step = steps[_currentStep];

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradientBackground),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(lesson['title'] as String),
          actions: [
            Text(
              '${_currentStep + 1}/${steps.length}',
              style: AppTextStyles.labelLarge.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: AbacusWidget(
                  height: 200,
                  numberOfRods: 4,
                  interactive: true,
                ),
              ),
              const Spacer(flex: 1),
              _buildStepContent(step),
              const Spacer(flex: 1),
              _buildNavigation(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(Map step) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              step['instruction'] as String,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(
                color: Colors.white,
                fontSize: 18,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigation() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _currentStep--),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.textHint),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Back'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _handleNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                _currentStep < _getStepsLength() - 1 ? 'Continue' : 'Complete',
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _getStepsLength() {
    final lesson = _lessons[widget.lessonId]!;
    return (lesson['steps'] as List).length;
  }

  void _handleNext() {
    if (_currentStep < _getStepsLength() - 1) {
      setState(() => _currentStep++);
    } else {
      _completeLesson();
    }
  }

  void _completeLesson() {
    context.read<UserProvider>().addXp(100 * widget.lessonId);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.accent),
            const SizedBox(width: 12),
            Text('+${100 * widget.lessonId} XP'),
          ],
        ),
      ),
    );
  }
}
