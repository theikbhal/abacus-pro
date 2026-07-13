class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int xpReward;
  final int gemReward;
  final AchievementRarity rarity;
  final bool isHidden;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.xpReward = 0,
    this.gemReward = 0,
    this.rarity = AchievementRarity.common,
    this.isHidden = false,
  });
}

enum AchievementRarity {
  common,
  rare,
  epic,
  legendary,
}

class AchievementProgress {
  final AchievementModel achievement;
  bool isUnlocked;
  final double progress;

  AchievementProgress({
    required this.achievement,
    this.isUnlocked = false,
    this.progress = 0,
  });
}

final List<AchievementModel> allAchievements = [
  AchievementModel(
    id: 'first_lesson',
    title: 'First Step',
    description: 'Complete your first lesson',
    icon: '🎯',
    xpReward: 50,
    gemReward: 10,
  ),
  AchievementModel(
    id: 'streak_7',
    title: 'Week Warrior',
    description: 'Maintain a 7-day streak',
    icon: '🔥',
    xpReward: 200,
    gemReward: 50,
    rarity: AchievementRarity.rare,
  ),
  AchievementModel(
    id: 'streak_30',
    title: 'Monthly Master',
    description: 'Maintain a 30-day streak',
    icon: '💎',
    xpReward: 1000,
    gemReward: 200,
    rarity: AchievementRarity.epic,
  ),
  AchievementModel(
    id: 'speed_demon',
    title: 'Speed Demon',
    description: 'Solve 10 problems in under 60 seconds',
    icon: '⚡',
    xpReward: 150,
    gemReward: 30,
    rarity: AchievementRarity.rare,
  ),
  AchievementModel(
    id: 'perfect_score',
    title: 'Perfect Score',
    description: 'Get 100% on any quiz',
    icon: '🏆',
    xpReward: 100,
    gemReward: 25,
  ),
  AchievementModel(
    id: 'level_10',
    title: 'Abacus Apprentice',
    description: 'Reach level 10',
    icon: '🌟',
    xpReward: 500,
    gemReward: 100,
    rarity: AchievementRarity.epic,
  ),
  AchievementModel(
    id: 'problems_100',
    title: 'Problem Solver',
    description: 'Solve 100 problems',
    icon: '🧮',
    xpReward: 100,
    gemReward: 20,
  ),
  AchievementModel(
    id: 'problems_1000',
    title: 'Math Machine',
    description: 'Solve 1000 problems',
    icon: '🤖',
    xpReward: 500,
    gemReward: 100,
    rarity: AchievementRarity.epic,
  ),
  AchievementModel(
    id: 'multiplier',
    title: 'Multiplier',
    description: 'Complete all multiplication lessons',
    icon: '✖️',
    xpReward: 300,
    gemReward: 75,
    rarity: AchievementRarity.rare,
  ),
  AchievementModel(
    id: 'anzan_master',
    title: 'Anzan Master',
    description: 'Master mental calculation without abacus',
    icon: '🧠',
    xpReward: 1000,
    gemReward: 300,
    rarity: AchievementRarity.legendary,
    isHidden: true,
  ),
  AchievementModel(
    id: 'sharer',
    title: 'Social Butterfly',
    description: 'Share your progress 5 times',
    icon: '🦋',
    xpReward: 50,
    gemReward: 15,
  ),
  AchievementModel(
    id: 'inviter',
    title: 'Friend Bringer',
    description: 'Invite 3 friends to Abacus Pro',
    icon: '👥',
    xpReward: 300,
    gemReward: 100,
    rarity: AchievementRarity.rare,
  ),
];
