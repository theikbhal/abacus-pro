class UserModel {
  final String id;
  final String name;
  final String email;
  final String photoUrl;
  final int xp;
  final int level;
  final int streak;
  final int highestStreak;
  final int gems;
  final List<String> achievements;
  final Map<String, int> lessonProgress;
  final double accuracy;
  final int problemsSolved;
  final int totalTimeSpent;

  UserModel({
    this.id = '',
    this.name = '',
    this.email = '',
    this.photoUrl = '',
    this.xp = 0,
    this.level = 1,
    this.streak = 0,
    this.highestStreak = 0,
    this.gems = 0,
    this.achievements = const [],
    this.lessonProgress = const {},
    this.accuracy = 0,
    this.problemsSolved = 0,
    this.totalTimeSpent = 0,
  });

  int get xpForNextLevel => level * 1000;
  int get xpProgress => xp % xpForNextLevel;
  double get levelProgress => xpProgress / xpForNextLevel;

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    int? xp,
    int? level,
    int? streak,
    int? highestStreak,
    int? gems,
    List<String>? achievements,
    Map<String, int>? lessonProgress,
    double? accuracy,
    int? problemsSolved,
    int? totalTimeSpent,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streak: streak ?? this.streak,
      highestStreak: highestStreak ?? this.highestStreak,
      gems: gems ?? this.gems,
      achievements: achievements ?? this.achievements,
      lessonProgress: lessonProgress ?? this.lessonProgress,
      accuracy: accuracy ?? this.accuracy,
      problemsSolved: problemsSolved ?? this.problemsSolved,
      totalTimeSpent: totalTimeSpent ?? this.totalTimeSpent,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
    'xp': xp,
    'level': level,
    'streak': streak,
    'highestStreak': highestStreak,
    'gems': gems,
    'achievements': achievements,
    'lessonProgress': lessonProgress,
    'accuracy': accuracy,
    'problemsSolved': problemsSolved,
    'totalTimeSpent': totalTimeSpent,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    photoUrl: json['photoUrl'] as String? ?? '',
    xp: json['xp'] as int? ?? 0,
    level: json['level'] as int? ?? 1,
    streak: json['streak'] as int? ?? 0,
    highestStreak: json['highestStreak'] as int? ?? 0,
    gems: json['gems'] as int? ?? 0,
    achievements: (json['achievements'] as List?)?.cast<String>() ?? [],
    lessonProgress: (json['lessonProgress'] as Map<String, dynamic>?)?.map(
      (k, v) => MapEntry(k, v as int),
    ) ?? {},
    accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
    problemsSolved: json['problemsSolved'] as int? ?? 0,
    totalTimeSpent: json['totalTimeSpent'] as int? ?? 0,
  );
}
