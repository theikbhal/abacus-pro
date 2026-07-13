class LessonModel {
  final String id;
  final String title;
  final String description;
  final String level;
  final int order;
  final int xpReward;
  final String? videoUrl;
  final List<LessonStep> steps;

  LessonModel({
    required this.id,
    required this.title,
    required this.description,
    required this.level,
    required this.order,
    this.xpReward = 100,
    this.videoUrl,
    this.steps = const [],
  });
}

class LessonStep {
  final String title;
  final String instruction;
  final LessonStepType type;
  final List<int>? expectedBeadMove;
  final String? hint;

  LessonStep({
    required this.title,
    required this.instruction,
    required this.type,
    this.expectedBeadMove,
    this.hint,
  });
}

enum LessonStepType {
  beadIntro,
  numberSet,
  addition,
  subtraction,
  formula,
  quiz,
}

class AbacusState {
  final List<List<bool>> rods;
  final int currentValue;

  AbacusState({
    required this.rods,
    this.currentValue = 0,
  });

  int get value {
    int total = 0;
    for (int i = 0; i < rods.length; i++) {
      final heavenBeads = rods[i][0] ? 5 : 0;
      int earthBeads = 0;
      for (int j = 1; j < rods[i].length; j++) {
        if (rods[i][j]) earthBeads++;
      }
      total += (heavenBeads + earthBeads) * (1 << (rods.length - 1 - i));
    }
    return total;
  }

  static final lessonAbacusStates = <String, AbacusState>{};
}
