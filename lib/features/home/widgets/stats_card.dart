import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/user_model.dart';

class StatsCard extends StatelessWidget {
  final UserModel user;

  const StatsCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildMiniStat('Problems', '${user.problemsSolved}', Icons.calculate_rounded, AppColors.info),
              _buildDivider(),
              _buildMiniStat('Accuracy', '${user.accuracy.toStringAsFixed(0)}%', Icons.track_changes_rounded, AppColors.accent),
              _buildDivider(),
              _buildMiniStat('XP Today', '+${user.xp % 100}', Icons.trending_up_rounded, AppColors.xpPurple),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildActivityDot(true),
              _buildActivityDot(true),
              _buildActivityDot(true),
              _buildActivityDot(true),
              _buildActivityDot(user.streak > 3),
              _buildActivityDot(user.streak > 4),
              _buildActivityDot(user.streak > 5),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.titleLarge.copyWith(fontSize: 16, color: Colors.white)),
          Text(label, style: AppTextStyles.labelSmall),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 40,
      color: AppColors.textHint.withValues(alpha: 0.2),
    );
  }

  Widget _buildActivityDot(bool active) {
    return Expanded(
      child: Container(
        height: 6,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          color: active ? AppColors.accent : AppColors.textHint.withValues(alpha: 0.2),
        ),
      ),
    );
  }
}
