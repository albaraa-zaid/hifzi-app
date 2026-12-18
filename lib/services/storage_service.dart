import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // الترحيب والاسم
  static bool get onboardingCompleted =>
      _prefs.getBool('onboarding_completed') ?? false;
  static Future<void> setOnboardingCompleted(bool value) =>
      _prefs.setBool('onboarding_completed', value);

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

  static bool get dailyReminder => _prefs.getBool('daily_reminder') ?? false;
  static Future<void> setDailyReminder(bool value) =>
      _prefs.setBool('daily_reminder', value);

  static String get language => _prefs.getString('language') ?? 'العربية';
  static Future<void> setLanguage(String value) =>
      _prefs.setString('language', value);

  static bool get isGoldenMember => _prefs.getBool('golden_member') ?? false;
  static Future<void> setGoldenMember(bool value) =>
      _prefs.setBool('golden_member', value);

  // التقدم الحقيقي (يبدأ من 0 دائماً)
  static List<String> get memorizedAyahs =>
      _prefs.getStringList('memorized_ayahs') ?? const <String>[];

  static Future<bool> toggleMemorized(int surahNumber, int ayahNumber) async {
    final key = '$surahNumber:$ayahNumber';
    final list = List<String>.from(memorizedAyahs);
    final added = !list.contains(key);
    if (added) {
      list.add(key);
      await setPoints(points + 10);
      await recordTodayActivity(ayahsDelta: 1);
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

  static int get activeDaysCount => _prefs.getInt('active_days_count') ?? 0;
  static int get listeningMinutes => _prefs.getInt('listening_minutes') ?? 0;

  static Future<void> addListeningMinutes(int minutes) async {
    if (minutes <= 0) return;
    await _prefs.setInt('listening_minutes', listeningMinutes + minutes);
    await recordTodayActivity(minutesDelta: minutes);
  }

  static String get lastQuizScore =>
      _prefs.getString('last_quiz_score') ?? 'لم تختبر بعد';
  static Future<void> setLastQuizScore(String value) =>
      _prefs.setString('last_quiz_score', value);

  // متابعة الحفظ (من آية إلى آية)
  static int get lastSurah => _prefs.getInt('last_surah') ?? 0;
  static int get lastFromAyah => _prefs.getInt('last_from_ayah') ?? 1;
  static int get lastToAyah => _prefs.getInt('last_to_ayah') ?? 5;

  static Future<void> setReadingRange({
    required int surahNumber,
    int fromAyah = 1,
    int toAyah = 5,
  }) async {
    await _prefs.setInt('last_surah', surahNumber);
    await _prefs.setInt('last_from_ayah', fromAyah);
    await _prefs.setInt('last_to_ayah', toAyah);
    final opened = List<String>.from(openedSurahs);
    final key = '$surahNumber';
    if (!opened.contains(key)) {
      opened.add(key);
      await _prefs.setStringList('opened_surahs', opened);
    }
    await recordTodayActivity(ayahsDelta: 0);
  }

  static List<String> get openedSurahs =>
      _prefs.getStringList('opened_surahs') ?? const <String>[];

  // المفضلة (افتراضياً 3 سور كحد أقصى للعرض في الإحصائيات إذا لم يضف المستخدم، أو حسب اختياره)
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

  // ملاحظات التفسير
  static String getNote(int surahNumber, int ayahNumber) =>
      _prefs.getString('note_${surahNumber}_$ayahNumber') ?? '';

  static Future<void> setNote(int surahNumber, int ayahNumber, String note) =>
      _prefs.setString('note_${surahNumber}_$ayahNumber', note);

  // نشاط الأسبوع (7 أيام)
  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static Map<String, int> get weeklyActivity {
    final raw = _prefs.getString('weekly_activity_json');
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  static Future<void> recordTodayActivity({
    int ayahsDelta = 0,
    int minutesDelta = 0,
  }) async {
    final now = DateTime.now();
    final todayKey = _dayKey(now);
    final map = weeklyActivity;
    final prev = map[todayKey] ?? 0;
    final added = (ayahsDelta > 0 ? ayahsDelta : 0) + (minutesDelta > 0 ? 1 : 0);
    map[todayKey] = prev + (added > 0 ? added : (prev == 0 ? 1 : 0));

    final lastActive = _prefs.getString('last_active_day');
    if (lastActive != todayKey) {
      await _prefs.setString('last_active_day', todayKey);
      await _prefs.setInt('active_days_count', activeDaysCount + 1);
      final yesterdayKey = _dayKey(now.subtract(const Duration(days: 1)));
      if (lastActive == yesterdayKey) {
        await setStreakDays(streakDays + 1);
      } else {
        await setStreakDays(1);
      }
    }

    await _prefs.setString('weekly_activity_json', jsonEncode(map));
  }

  static List<int> getLast7DaysActivity() {
    final map = weeklyActivity;
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      return map[_dayKey(day)] ?? 0;
    });
  }

  // تسجيل الخروج (مسح بيانات المستخدم مع الحفاظ على عدم وجود تقدم وهمي)
  static Future<void> signOut() async {
    await _prefs.clear();
  }
}
