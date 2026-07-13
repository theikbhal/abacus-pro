import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class UserProvider extends ChangeNotifier {
  final StorageService _storage;
  UserModel _user = UserModel();
  final bool _isLoading = false;

  UserProvider(this._storage) {
    _loadUser();
  }

  UserModel get user => _user;
  bool get isLoading => _isLoading;

  void _loadUser() {
    final saved = _storage.getUser();
    if (saved != null) {
      _user = saved;
    }
  }

  Future<void> saveUser() async {
    await _storage.saveUser(_user);
  }

  Future<void> updateUser(UserModel user) async {
    _user = user;
    await saveUser();
    notifyListeners();
  }

  Future<void> addXp(int amount) async {
    _user = _user.copyWith(xp: _user.xp + amount);
    while (_user.xp >= _user.level * 1000) {
      _user = _user.copyWith(
        xp: _user.xp - _user.level * 1000,
        level: _user.level + 1,
      );
    }
    await saveUser();
    notifyListeners();
  }

  Future<void> addGems(int amount) async {
    _user = _user.copyWith(gems: _user.gems + amount);
    await saveUser();
    notifyListeners();
  }

  Future<void> incrementStreak() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastActive = _storage.getLastActiveDate();

    if (lastActive == today) return;

    final yesterday = DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);

    if (lastActive == yesterday) {
      _user = _user.copyWith(streak: _user.streak + 1);
    } else {
      _user = _user.copyWith(streak: 1);
    }

    if (_user.streak > _user.highestStreak) {
      _user = _user.copyWith(highestStreak: _user.streak);
    }

    await _storage.setLastActiveDate(today);
    await saveUser();
    notifyListeners();
  }

  Future<void> completeProblem({required bool correct}) async {
    _user = _user.copyWith(
      problemsSolved: _user.problemsSolved + 1,
      totalTimeSpent: _user.totalTimeSpent + 1,
    );
    if (correct) {
      final totalCorrect = _user.problemsSolved + 1;
      _user = _user.copyWith(
        accuracy: ((_user.accuracy * _user.problemsSolved + 100) / totalCorrect),
      );
    } else {
      final totalAttempts = _user.problemsSolved + 1;
      _user = _user.copyWith(
        accuracy: ((_user.accuracy * _user.problemsSolved) / totalAttempts),
      );
    }
    await saveUser();
    notifyListeners();
  }

  Future<void> unlockAchievement(String id) async {
    if (!_user.achievements.contains(id)) {
      _user = _user.copyWith(
        achievements: [..._user.achievements, id],
      );
      await saveUser();
      notifyListeners();
    }
  }

  Future<void> updateLessonProgress(String lessonId, int progress) async {
    final updated = Map<String, int>.from(_user.lessonProgress);
    updated[lessonId] = progress;
    _user = _user.copyWith(lessonProgress: updated);
    await saveUser();
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _user = _user.copyWith(name: name);
    await saveUser();
    notifyListeners();
  }

  Future<void> setUserEmail(String email) async {
    _user = _user.copyWith(email: email);
    await saveUser();
    notifyListeners();
  }

  Future<void> setUserPhoto(String url) async {
    _user = _user.copyWith(photoUrl: url);
    await saveUser();
    notifyListeners();
  }

  Future<void> resetProgress() async {
    _user = UserModel();
    await _storage.clear();
    notifyListeners();
  }
}
