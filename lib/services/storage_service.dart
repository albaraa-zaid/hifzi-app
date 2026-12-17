import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // الاسم
  static String get userName => _prefs.getString('user_name') ?? '';
  static Future<void> setUserName(String value) =>
      _prefs.setString('user_name', value);

  // الإعدادات
  static int get dailyGoal => _prefs.getInt('daily_goal') ?? 5;
  static Future<void> setDailyGoal(int value) =>
      _prefs.setInt('daily_goal', value);

  static String get reciterCode =>
      _prefs.getString('reciter_code') ?? 'ar.alafasy';
  static Future<void> setReciterCode(String value) =>
      _prefs.setString('reciter_code', value);

  static bool get isDark => _prefs.getBool('is_dark') ?? false;
  static Future<void> setIsDark(bool value) => _prefs.setBool('is_dark', value);

  static double get fontSize => _prefs.getDouble('font_size') ?? 24.0;
  static Future<void> setFontSize(double value) =>
      _prefs.setDouble('font_size', value);

  // التقدم الحقيقي (يبدأ من 0 دائماً - لا تقدم وهمي)
  static List<String> get memorizedAyahs =>
      _prefs.getStringList('memorized_ayahs') ?? const <String>[];

  static Future<bool> toggleMemorized(int surahNumber, int ayahNumber) async {
    final key = '$surahNumber:$ayahNumber';
    final list = List<String>.from(memorizedAyahs);
    final added = !list.contains(key);
    if (added) {
      list.add(key);
      await setPoints(points + 10);
    } else {
      list.remove(key);
    }
    await _prefs.setStringList('memorized_ayahs', list);
    return added;
  }

  static int get points => _prefs.getInt('points') ?? 0;
  static Future<void> setPoints(int value) => _prefs.setInt('points', value);

  static int get streakDays => _prefs.getInt('streak_days') ?? 0;
  static Future<void> setStreakDays(int value) =>
      _prefs.setInt('streak_days', value);

  static String get lastQuizScore =>
      _prefs.getString('last_quiz_score') ?? 'لم تختبر بعد';
  static Future<void> setLastQuizScore(String value) =>
      _prefs.setString('last_quiz_score', value);

  // آخر قراءة والسور المفتوحة
  static int get lastSurah => _prefs.getInt('last_surah') ?? 0;
  static Future<void> setLastSurah(int surahNumber) async {
    await _prefs.setInt('last_surah', surahNumber);
    final opened = List<String>.from(openedSurahs);
    final key = '$surahNumber';
    if (!opened.contains(key)) {
      opened.add(key);
      await _prefs.setStringList('opened_surahs', opened);
    }
  }

  static List<String> get openedSurahs =>
      _prefs.getStringList('opened_surahs') ?? const <String>[];

  // المفضلة
  static List<String> get favorites =>
      _prefs.getStringList('favorites') ?? const <String>[];

  static Future<void> toggleFavorite(int surahNumber) async {
    final list = List<String>.from(favorites);
    final key = '$surahNumber';
    if (list.contains(key)) {
      list.remove(key);
    } else {
      list.add(key);
    }
    await _prefs.setStringList('favorites', list);
  }
}
