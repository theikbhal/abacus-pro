import 'package:share_plus/share_plus.dart';
import '../models/user_model.dart';

class ShareService {
  static const String appStoreUrl = 'https://abacuspro.app/download';
  static const String referralBaseUrl = 'https://abacuspro.app/join';

  Future<void> shareProgress(UserModel user) async {
    final message = '''
🧮 I've mastered ${user.problemsSolved} problems on Abacus Pro!
🏆 Level ${user.level} • ${user.xp} XP • 🔥 ${user.streak}-day streak
Download and challenge me! $appStoreUrl
''';
    await Share.share(message);
  }

  Future<void> shareAchievement(String title, String description) async {
    final message = '''
🏅 I unlocked "$title" on Abacus Pro!
$description
Download and start your journey! $appStoreUrl
''';
    await Share.share(message);
  }

  Future<void> shareCertificate({
    required String name,
    required String level,
    required int score,
    required String date,
  }) async {
    final message = '''
🎓 ABACUS CERTIFICATE
━━━━━━━━━━━━━━━━
Name: $name
Level: $level
Score: $score%
Date: $date
━━━━━━━━━━━━━━━━
Master abacus with Abacus Pro! $appStoreUrl
''';
    await Share.share(message);
  }

  Future<void> inviteFriend(String referralCode) async {
    final message = '''
🎁 Join me on Abacus Pro and get FREE bonus XP!
Use my referral code: $referralCode
Download: $referralBaseUrl?ref=$referralCode
''';
    await Share.share(message);
  }

  Future<void> shareDailyChallenge(int score, int total) async {
    final message = '''
⚡ Daily Challenge completed: $score/$total on Abacus Pro!
Can you beat my score? $appStoreUrl
''';
    await Share.share(message);
  }

  Future<void> shareMultiplayerResult({
    required bool won,
    required String opponent,
    required int myScore,
    required int opponentScore,
  }) async {
    final emoji = won ? '🏆' : '💪';
    final message = '''
$emoji Abacus Battle Result!
Me: $myScore vs $opponent: $opponentScore
${won ? 'Victory! 🎉' : 'Rematch! 🔥'}
Challenge your friends! $appStoreUrl
''';
    await Share.share(message);
  }
}
