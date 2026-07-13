import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class LessonCard extends StatelessWidget {
  final String title;
  final String description;
  final int lessonNumber;
  final double progress;
  final int xpReward;
  final bool locked;
  final VoidCallback onTap;

  const LessonCard({
    super.key,
    required this.title,
    required this.description,
    required this.lessonNumber,
    required this.progress,
    this.xpReward = 100,
    this.locked = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: locked ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: locked
              ? AppColors.card.withValues(alpha: 0.5)
              : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: locked
                ? AppColors.textHint.withValues(alpha: 0.1)
                : AppColors.primary.withValues(alpha: 0.2),
          ),
        ),
        child: Opacity(
          opacity: locked ? 0.5 : 1,
          child: Row(
            children: [
              _buildLessonNumber(),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.titleLarge.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        if (locked) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.lock_rounded, size: 16, color: AppColors.textHint),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (progress > 0) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: AppColors.surfaceLight,
                          valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!locked) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.xpPurple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome_rounded, size: 12, color: AppColors.xpPurple),
                      const SizedBox(width: 4),
                      Text(
                        '+$xpReward',
                        style: AppTextStyles.xpText.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Icon(
                locked ? Icons.lock_rounded : Icons.arrow_forward_ios_rounded,
                color: locked ? AppColors.textHint : AppColors.textSecondary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessonNumber() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: progress > 0
            ? AppColors.gradientPrimary
            : LinearGradient(
                colors: [
                  AppColors.surfaceLight,
                  AppColors.surfaceLight,
                ],
              ),
        border: Border.all(
          color: progress > 0
              ? AppColors.primaryLight
              : AppColors.textHint.withValues(alpha: 0.3),
        ),
      ),
      child: Center(
        child: Text(
          '$lessonNumber',
          style: AppTextStyles.titleLarge.copyWith(
            color: progress > 0 ? Colors.white : AppColors.textHint,
          ),
        ),
      ),
    );
  }
}
