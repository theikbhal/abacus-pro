import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/achievement_model.dart';
import '../../../providers/user_provider.dart';
import '../../../services/share_service.dart';
import 'achievements_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradientBackground),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              _buildProfileHeader(user),
              const SizedBox(height: 24),
              _buildStatsGrid(user.xp, user.level, user.streak, user.gems),
              const SizedBox(height: 24),
              _buildSectionTitle('Achievements'),
              const SizedBox(height: 12),
              _buildAchievementPreview(context, user.achievements),
              const SizedBox(height: 24),
              _buildSectionTitle('Settings'),
              const SizedBox(height: 12),
              _buildSettings(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(user) {
    return Row(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.gradientSunset,
            boxShadow: [
              BoxShadow(color: AppColors.secondary.withValues(alpha: 0.3), blurRadius: 16),
            ],
          ),
          child: Center(
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
              style: AppTextStyles.displaySmall.copyWith(color: Colors.white),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name.isEmpty ? 'Abacus Master' : user.name,
                style: AppTextStyles.headlineLarge.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text('Keep practicing to level up!', style: AppTextStyles.bodyMedium),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => ShareService().shareProgress(user),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.share_rounded, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(int xp, int level, int streak, int gems) {
    return Row(
      children: [
        _StatCard(label: 'Total XP', value: '$xp', icon: Icons.auto_awesome_rounded, color: AppColors.xpPurple),
        const SizedBox(width: 12),
        _StatCard(label: 'Level', value: '$level', icon: Icons.trending_up_rounded, color: AppColors.primary),
        const SizedBox(width: 12),
        _StatCard(label: 'Best Streak', value: '$streak', icon: Icons.local_fire_department_rounded, color: AppColors.streakOrange),
        const SizedBox(width: 12),
        _StatCard(label: 'Gems', value: '$gems', icon: Icons.diamond_rounded, color: AppColors.accent),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: AppTextStyles.titleLarge.copyWith(color: Colors.white, fontSize: 18));
  }

  Widget _buildAchievementPreview(BuildContext context, List<String> unlockedIds) {
    final unlocked = allAchievements.where((a) => unlockedIds.contains(a.id)).toList();
    final preview = allAchievements.take(6).toList();

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AchievementsScreen())),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text('${unlocked.length}/${allAchievements.length}', style: AppTextStyles.titleLarge.copyWith(color: AppColors.primaryLight)),
                const Spacer(),
                Text('View All', style: AppTextStyles.bodySmall.copyWith(color: AppColors.primaryLight)),
                const Icon(Icons.chevron_right, color: AppColors.primaryLight, size: 16),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: preview.map((a) {
                final isUnlocked = unlockedIds.contains(a.id);
                return Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isUnlocked ? a.rarity == AchievementRarity.legendary
                        ? AppColors.gold.withValues(alpha: 0.3)
                        : AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.surfaceLight,
                    border: Border.all(
                      color: isUnlocked ? AppColors.primaryLight.withValues(alpha: 0.5) : AppColors.textHint.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Center(
                    child: Text(a.icon, style: TextStyle(fontSize: isUnlocked ? 22 : 18, color: isUnlocked ? null : AppColors.textHint)),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettings() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _SettingTile(icon: Icons.notifications_rounded, label: 'Notifications', trailing: Switch(value: true, onChanged: (_) {})),
          const Divider(color: AppColors.textHint, height: 1),
          _SettingTile(icon: Icons.volume_up_rounded, label: 'Sound', trailing: Switch(value: true, onChanged: (_) {})),
          const Divider(color: AppColors.textHint, height: 1),
          _SettingTile(icon: Icons.music_note_rounded, label: 'Music', trailing: Switch(value: true, onChanged: (_) {})),
          const Divider(color: AppColors.textHint, height: 1),
          _SettingTile(icon: Icons.download_rounded, label: 'Export Progress', trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary)),
          const Divider(color: AppColors.textHint, height: 1),
          _SettingTile(icon: Icons.info_outline_rounded, label: 'About', trailing: const Text('v1.0.0', style: TextStyle(color: AppColors.textHint))),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value, style: AppTextStyles.titleLarge.copyWith(color: color, fontSize: 16)),
            Text(label, style: AppTextStyles.labelSmall.copyWith(fontSize: 9)),
          ],
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;

  const _SettingTile({required this.icon, required this.label, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 22),
          const SizedBox(width: 16),
          Expanded(child: Text(label, style: AppTextStyles.titleMedium.copyWith(color: Colors.white))),
          trailing,
        ],
      ),
    );
  }
}
