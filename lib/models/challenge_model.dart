enum ChallengeType {
  daily,
  speed,
  anzan,
  multiplayer,
}

enum ChallengeDifficulty {
  beginner,
  intermediate,
  advanced,
  expert,
}

class ChallengeModel {
  final String id;
  final String title;
  final String description;
  final ChallengeType type;
  final ChallengeDifficulty difficulty;
  final int xpReward;
  final int gemReward;
  final int timeLimitSeconds;
  final int questionCount;
  final List<ChallengeQuestion> questions;

  ChallengeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.difficulty,
    this.xpReward = 100,
    this.gemReward = 10,
    this.timeLimitSeconds = 60,
    this.questionCount = 10,
    this.questions = const [],
  });
}

class ChallengeQuestion {
  final String displayText;
  final int answer;
  final List<int> options;
  final bool usesAbacus;

  ChallengeQuestion({
    required this.displayText,
    required this.answer,
    this.options = const [],
    this.usesAbacus = true,
  });

  factory ChallengeQuestion.generate({
    required int maxDigits,
    String operator = '+',
  }) {
    final a = (maxDigits == 1)
        ? DateTime.now().millisecondsSinceEpoch % 9 + 1
        : (DateTime.now().millisecondsSinceEpoch % (9 * maxDigits) + 1);
    final b = (maxDigits == 1)
        ? (DateTime.now().millisecondsSinceEpoch ~/ 10) % 9 + 1
        : ((DateTime.now().millisecondsSinceEpoch ~/ 10) % (9 * maxDigits) + 1);
    final answer = operator == '+' ? a + b : a - b;
    final displayText = '$a $operator $b';

    final opts = <int>{answer};
    while (opts.length < 4) {
      opts.add(answer + ((DateTime.now().millisecondsSinceEpoch % 21) - 10));
    }
    final options = opts.toList()..shuffle();

    return ChallengeQuestion(
      displayText: displayText,
      answer: answer,
      options: options,
    );
  }
}
