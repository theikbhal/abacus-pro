import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/achievement_model.dart';
import '../../../providers/user_provider.dart';
import '../../../services/share_service.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final unlockedIds = context.watch<UserProvider>().user.achievements;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradientBackground),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Achievements')),
        body: SafeArea(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: allAchievements.length + 1,
            itemBuilder: (_, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    '${unlockedIds.length}/${allAchievements.length} Unlocked',
                    style: AppTextStyles.titleLarge.copyWith(color: AppColors.textSecondary),
                  ),
                );
              }
              final achievement = allAchievements[index - 1];
              final isUnlocked = unlockedIds.contains(achievement.id);
              return _AchievementCard(achievement: achievement, isUnlocked: isUnlocked);
            },
          ),
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final AchievementModel achievement;
  final bool isUnlocked;

  const _AchievementCard({required this.achievement, required this.isUnlocked});

  @override
  Widget build(BuildContext context) {
    final rarityColors = {
      AchievementRarity.common: AppColors.textSecondary,
      AchievementRarity.rare: AppColors.info,
      AchievementRarity.epic: AppColors.xpPurple,
      AchievementRarity.legendary: AppColors.gold,
    };

    final color = rarityColors[achievement.rarity] ?? AppColors.textSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnlocked ? color.withValues(alpha: 0.08) : AppColors.card.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked ? color.withValues(alpha: 0.3) : AppColors.textHint.withValues(alpha: 0.1),
        ),
      ),
      child: Opacity(
        opacity: isUnlocked ? 1 : 0.5,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isUnlocked ? color.withValues(alpha: 0.2) : AppColors.surfaceLight,
                border: Border.all(color: isUnlocked ? color.withValues(alpha: 0.4) : AppColors.textHint.withValues(alpha: 0.15)),
              ),
              child: Center(
                child: Text(achievement.icon, style: TextStyle(fontSize: isUnlocked ? 26 : 22)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(achievement.title, style: AppTextStyles.titleMedium.copyWith(color: Colors.white)),
                      const SizedBox(width: 8),
                      if (achievement.rarity != AchievementRarity.common)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            achievement.rarity.name.toUpperCase(),
                            style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isUnlocked ? achievement.description : '???',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
            if (isUnlocked)
              GestureDetector(
                onTap: () => ShareService().shareAchievement(achievement.title, achievement.description),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.share_rounded, color: color, size: 18),
                ),
              ),
            const SizedBox(width: 8),
            if (isUnlocked)
              const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 20)
            else
              const Icon(Icons.lock_rounded, color: AppColors.textHint, size: 18),
          ],
        ),
      ),
    );
  }
}
