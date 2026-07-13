import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../providers/user_provider.dart';
import '../../../services/share_service.dart';

class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradientBackground),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Share & Invite')),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildShareCard(user),
                const SizedBox(height: 24),
                _buildShareOptions(user),
                const SizedBox(height: 24),
                _buildReferralSection(),
                const SizedBox(height: 24),
                _buildCertificateSection(user),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShareCard(user) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.3),
            AppColors.secondary.withValues(alpha: 0.15),
          ],
        ),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.gradientSunset,
              boxShadow: [
                BoxShadow(color: AppColors.secondary.withValues(alpha: 0.3), blurRadius: 16),
              ],
            ),
            child: const Center(
              child: Icon(Icons.share_rounded, color: Colors.white, size: 36),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Share Your Progress',
            style: AppTextStyles.headlineMedium.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Inspire others and earn bonus XP!',
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => ShareService().shareProgress(user),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: AppColors.gradientSunset,
                boxShadow: [
                  BoxShadow(color: AppColors.secondary.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 6)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.share_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  Text('Share Now', style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareOptions(user) {
    final options = [
      {'icon': Icons.share_rounded, 'label': 'Share Progress', 'color': AppColors.primary, 'onTap': () => ShareService().shareProgress(user)},
      {'icon': Icons.share_rounded, 'label': 'Share Achievement', 'color': AppColors.xpPurple, 'onTap': () => ShareService().shareProgress(user)},
      {'icon': Icons.share_rounded, 'label': 'Share Challenge Result', 'color': AppColors.secondary, 'onTap': () => ShareService().shareDailyChallenge(8, 10)},
      {'icon': Icons.share_rounded, 'label': 'Share Multiplayer Win', 'color': AppColors.accent, 'onTap': () => ShareService().shareMultiplayerResult(won: true, opponent: 'Player 2', myScore: 12, opponentScore: 8)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Share', style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
        const SizedBox(height: 12),
        ...options.map((opt) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _ShareOptionTile(
            icon: opt['icon'] as IconData,
            label: opt['label'] as String,
            color: opt['color'] as Color,
            onTap: opt['onTap'] as VoidCallback,
          ),
        )),
      ],
    );
  }

  Widget _buildReferralSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.streakOrange.withValues(alpha: 0.15),
            AppColors.secondary.withValues(alpha: 0.1),
          ],
        ),
        border: Border.all(color: AppColors.streakOrange.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.streakOrange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.person_add_rounded, color: AppColors.streakOrange, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Invite Friends', style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
                    const SizedBox(height: 4),
                    Text('Get 500 XP per referral!', style: AppTextStyles.bodySmall.copyWith(color: AppColors.streakOrange)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildReferralStats(),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => ShareService().inviteFriend('ABACUS123'),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: AppColors.gradientGold,
              ),
              child: Center(
                child: Text(
                  'Invite Friends',
                  style: AppTextStyles.titleLarge.copyWith(color: Colors.black, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferralStats() {
    return Row(
      children: [
        _ReferralStat(label: 'Invited', value: '0', color: AppColors.textSecondary),
        const SizedBox(width: 12),
        _ReferralStat(label: 'Bonus Earned', value: '+0 XP', color: AppColors.xpPurple),
        const SizedBox(width: 12),
        _ReferralStat(label: 'Your Code', value: 'ABACUS123', color: AppColors.streakOrange),
      ],
    );
  }

  Widget _buildCertificateSection(user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Certificates', style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
          const SizedBox(height: 12),
          _CertificateCard(
            title: 'Level 1 Certificate',
            description: 'Beginner Bead Basics',
            date: DateTime.now().toIso8601String().substring(0, 10),
            onShare: () => ShareService().shareCertificate(
              name: user.name.isEmpty ? 'Abacus Master' : user.name,
              level: '1 - Beginner',
              score: 85,
              date: DateTime.now().toIso8601String().substring(0, 10),
            ),
            onSave: () {},
          ),
        ],
      ),
    );
  }
}

class _ShareOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShareOptionTile({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Text(label, style: AppTextStyles.titleMedium.copyWith(color: Colors.white)),
            const Spacer(),
            const Icon(Icons.chevron_right, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

class _ReferralStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ReferralStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(value, style: AppTextStyles.titleMedium.copyWith(color: color, fontWeight: FontWeight.w700)),
            Text(label, style: AppTextStyles.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  final String title;
  final String description;
  final String date;
  final VoidCallback onShare;
  final VoidCallback onSave;

  const _CertificateCard({
    required this.title,
    required this.description,
    required this.date,
    required this.onShare,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_rounded, color: AppColors.gold),
              const SizedBox(width: 8),
              Text(title, style: AppTextStyles.titleLarge.copyWith(color: Colors.white)),
            ],
          ),
          const SizedBox(height: 8),
          Text(description, style: AppTextStyles.bodySmall),
          const SizedBox(height: 4),
          Text(date, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textHint)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onShare,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.share_rounded, size: 16, color: AppColors.primaryLight),
                          SizedBox(width: 6),
                          Text('Share', style: TextStyle(color: AppColors.primaryLight)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: onSave,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.download_rounded, size: 16, color: AppColors.accent),
                          SizedBox(width: 6),
                          Text('Save', style: TextStyle(color: AppColors.accent)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
