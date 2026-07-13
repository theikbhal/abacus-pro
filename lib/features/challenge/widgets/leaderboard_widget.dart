import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class LeaderboardWidget extends StatelessWidget {
  const LeaderboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final players = [
      {'name': 'AbacusKing', 'xp': 15420, 'level': 15, 'avatar': '👑'},
      {'name': 'MathWizard', 'xp': 12850, 'level': 13, 'avatar': '🧙'},
      {'name': 'You', 'xp': 8940, 'level': 9, 'avatar': '⭐'},
      {'name': 'SorobanPro', 'xp': 7620, 'level': 8, 'avatar': '🧮'},
      {'name': 'QuickCalc', 'xp': 5430, 'level': 6, 'avatar': '⚡'},
    ];

    return Column(
      children: List.generate(players.length, (i) {
        final player = players[i];
        final isMe = player['name'] == 'You';
        final rankColors = [AppColors.gold, AppColors.silver, AppColors.bronze];
        final rankColor = i < 3 ? rankColors[i] : AppColors.textHint;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isMe ? AppColors.primary.withValues(alpha: 0.15) : AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: isMe ? Border.all(color: AppColors.primary.withValues(alpha: 0.3)) : null,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 32,
                child: Text(
                  '${i + 1}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.titleLarge.copyWith(color: rankColor),
                ),
              ),
              Text(player['avatar'] as String, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          player['name'] as String,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: isMe ? AppColors.primaryLight : Colors.white,
                            fontWeight: isMe ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('YOU', style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.primaryLight, fontSize: 8,
                            )),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      'Level ${player['level']}',
                      style: AppTextStyles.labelSmall,
                    ),
                  ],
                ),
              ),
              Text(
                '${player['xp']} XP',
                style: AppTextStyles.labelLarge.copyWith(color: AppColors.xpPurple),
              ),
            ],
          ),
        );
      }),
    );
  }
}
