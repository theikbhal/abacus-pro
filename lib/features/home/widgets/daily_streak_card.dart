import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class DailyStreakCard extends StatelessWidget {
  final int streak;

  const DailyStreakCard({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final days = List.generate(7, (i) {
      final dayNames = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      return dayNames[i];
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.streakOrange.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.gradientGold,
              boxShadow: [
                BoxShadow(
                  color: AppColors.streakOrange.withValues(alpha: 0.4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.black,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '$streak',
                      style: AppTextStyles.displaySmall.copyWith(
                        color: AppColors.streakOrange,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'day streak',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(7, (i) {
                    final isActive = i < streak % 7;
                    return Container(
                      margin: const EdgeInsets.only(right: 4),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isActive
                            ? AppColors.gradientGold
                            : LinearGradient(
                                colors: [
                                  AppColors.textHint.withValues(alpha: 0.2),
                                  AppColors.textHint.withValues(alpha: 0.2),
                                ],
                              ),
                      ),
                      child: Center(
                        child: Text(
                          days[i],
                          style: TextStyle(
                            color: isActive ? Colors.black : AppColors.textHint,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                '${streak >= 7 ? streak * 50 : 50}',
                style: AppTextStyles.xpText.copyWith(fontSize: 16),
              ),
              Text('XP/day', style: AppTextStyles.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}
