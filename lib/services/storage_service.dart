import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class StorageService {
  static const _userKey = 'user_data';
  static const _onboardingComplete = 'onboarding_complete';
  static const _lastActiveDate = 'last_active_date';
  static const _notificationEnabled = 'notification_enabled';
  static const _soundEnabled = 'sound_enabled';
  static const _musicEnabled = 'music_enabled';
  static const _referralCode = 'referral_code';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveUser(UserModel user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  UserModel? getUser() {
    final data = _prefs.getString(_userKey);
    if (data == null) return null;
    return UserModel.fromJson(jsonDecode(data) as Map<String, dynamic>);
  }

  Future<void> setOnboardingComplete(bool value) async {
    await _prefs.setBool(_onboardingComplete, value);
  }

  bool isOnboardingComplete() {
    return _prefs.getBool(_onboardingComplete) ?? false;
  }

  Future<void> setLastActiveDate(String date) async {
    await _prefs.setString(_lastActiveDate, date);
  }

  String? getLastActiveDate() {
    return _prefs.getString(_lastActiveDate);
  }

  Future<void> setNotificationEnabled(bool value) async {
    await _prefs.setBool(_notificationEnabled, value);
  }

  bool isNotificationEnabled() {
    return _prefs.getBool(_notificationEnabled) ?? true;
  }

  Future<void> setSoundEnabled(bool value) async {
    await _prefs.setBool(_soundEnabled, value);
  }

  bool isSoundEnabled() {
    return _prefs.getBool(_soundEnabled) ?? true;
  }

  Future<void> setMusicEnabled(bool value) async {
    await _prefs.setBool(_musicEnabled, value);
  }

  bool isMusicEnabled() {
    return _prefs.getBool(_musicEnabled) ?? true;
  }

  Future<void> setReferralCode(String code) async {
    await _prefs.setString(_referralCode, code);
  }

  String? getReferralCode() {
    return _prefs.getString(_referralCode);
  }

  Future<void> clear() async {
    await _prefs.clear();
  }
}
