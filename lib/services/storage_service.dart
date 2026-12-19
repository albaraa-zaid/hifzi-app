import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static const _kOnboardingDone = 'onboarding_done';
  static const _kIsDark = 'is_dark';
  static const _kFontSize = 'font_size';
  static const _kReciterCode = 'reciter_code';
  static const _kRemindersEnabled = 'reminders_enabled';
  static const _kReminderTime = 'reminder_time';

  static const _kUserName = 'user_name';
  static const _kDailyGoal = 'daily_goal';

  static const _kMemorizedAyahs = 'memorized_ayahs';
  static const _kFavorites = 'favorites';
  static const _kNotes = 'notes';
  static const _kOpenedSurahs = 'opened_surahs';
  static const _kPoints = 'points';
  static const _kStreak = 'streak';
  static const _kListeningMinutes = 'listening_minutes';
  static const _kLastSurah = 'last_surah';
  static const _kFromAyah = 'from_ayah';
  static const _kToAyah = 'to_ayah';
  static const _kLastQuizScore = 'last_quiz_score';
  static const _kLastActiveDay = 'last_active_day';
  static const _kActiveDays = 'active_days';
  static const _kDailyActivity = 'daily_activity';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String _dayKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static Future<void> _recordActivity({
    int pointsDelta = 0,
    int minutesDelta = 0,
    int quizDelta = 0,
    int ayahsDelta = 0,
  }) async {
    final today = _dayKey(DateTime.now());

    final lastDay = _prefs.getString(_kLastActiveDay);
    if (lastDay != today) {
      final yesterday = _dayKey(DateTime.now().subtract(const Duration(days: 1)));
      final currentStreak = _prefs.getInt(_kStreak) ?? 0;
      final nextStreak = lastDay == yesterday ? currentStreak + 1 : 1;
      await _prefs.setInt(_kStreak, nextStreak);
      await _prefs.setString(_kLastActiveDay, today);
    }

    final activeDays = _prefs.getStringList(_kActiveDays)?.toSet() ?? <String>{};
    activeDays.add(today);
    await _prefs.setStringList(_kActiveDays, activeDays.toList());

    final rawMap = _prefs.getString(_kDailyActivity);
    Map<String, dynamic> activityMap = {};
    if (rawMap != null && rawMap.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawMap);
        if (decoded is Map<String, dynamic>) {
          activityMap = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        activityMap = {};
      }
    }

    final existing = activityMap[today] is Map
        ? Map<String, dynamic>.from(activityMap[today] as Map)
        : <String, dynamic>{
            'points': 0,
            'minutes': 0,
            'quiz': 0,
            'ayahs': 0,
            'actions': 0,
          };

    existing['points'] = ((existing['points'] as int?) ?? 0) + pointsDelta;
    existing['minutes'] = ((existing['minutes'] as int?) ?? 0) + minutesDelta;
    existing['quiz'] = ((existing['quiz'] as int?) ?? 0) + quizDelta;
    existing['ayahs'] = ((existing['ayahs'] as int?) ?? 0) + ayahsDelta;
    existing['actions'] = ((existing['actions'] as int?) ?? 0) + 1;
    activityMap[today] = existing;

    await _prefs.setString(_kDailyActivity, jsonEncode(activityMap));
  }

  static Future<void> recordTodayActivity({
    int pointsDelta = 0,
    int minutesDelta = 0,
    int quizDelta = 0,
    int ayahsDelta = 0,
  }) async {
    await _recordActivity(
      pointsDelta: pointsDelta,
      minutesDelta: minutesDelta,
      quizDelta: quizDelta,
      ayahsDelta: ayahsDelta,
    );
  }

  static bool get onboardingDone => _prefs.getBool(_kOnboardingDone) ?? false;
  static Future<void> setOnboardingDone(bool v) => _prefs.setBool(_kOnboardingDone, v);

  static bool get isDark => _prefs.getBool(_kIsDark) ?? false;
  static Future<void> setIsDark(bool v) => _prefs.setBool(_kIsDark, v);

  static double get fontSize => _prefs.getDouble(_kFontSize) ?? 26.0;
  static Future<void> setFontSize(double v) => _prefs.setDouble(_kFontSize, v);

  static String get reciterCode => _prefs.getString(_kReciterCode) ?? 'ar.alafasy';
  static Future<void> setReciterCode(String v) => _prefs.setString(_kReciterCode, v);

  static bool get remindersEnabled => _prefs.getBool(_kRemindersEnabled) ?? false;
  static Future<void> setRemindersEnabled(bool v) => _prefs.setBool(_kRemindersEnabled, v);

  static String get reminderTime => _prefs.getString(_kReminderTime) ?? '20:00';
  static Future<void> setReminderTime(String v) => _prefs.setString(_kReminderTime, v);

  static String get userName => _prefs.getString(_kUserName) ?? '';
  static Future<void> setUserName(String v) => _prefs.setString(_kUserName, v.trim());

  static int get dailyGoal => _prefs.getInt(_kDailyGoal) ?? 5;
  static Future<void> setDailyGoal(int v) => _prefs.setInt(_kDailyGoal, v.clamp(1, 200));

  static List<String> get memorizedAyahs => _prefs.getStringList(_kMemorizedAyahs) ?? const [];
  static bool isMemorized(int surah, int ayah) => memorizedAyahs.contains('$surah:$ayah');

  static Future<void> toggleMemorized(int surah, int ayah) async {
    final items = memorizedAyahs.toSet();
    final key = '$surah:$ayah';
    final adding = !items.contains(key);
    if (adding) {
      items.add(key);
      await addPoints(10);
      await _recordActivity(ayahsDelta: 1);
    } else {
      items.remove(key);
    }
    await _prefs.setStringList(_kMemorizedAyahs, items.toList());
  }

  static List<String> get favorites => _prefs.getStringList(_kFavorites) ?? const [];
  static bool isFavorite(int surah, int ayah) => favorites.contains('$surah:$ayah');

  static Future<void> toggleFavorite(String key) async {
    final items = favorites.toSet();
    if (items.contains(key)) {
      items.remove(key);
    } else {
      items.add(key);
    }
    await _prefs.setStringList(_kFavorites, items.toList());
  }

  static Map<String, String> get _notesMap {
    final raw = _prefs.getString(_kNotes);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  static String getNote(int surah, int ayah) => _notesMap['$surah:$ayah'] ?? '';

  static Future<void> setNote(int surah, int ayah, String text) async {
    final map = _notesMap;
    final key = '$surah:$ayah';
    if (text.trim().isEmpty) {
      map.remove(key);
    } else {
      map[key] = text.trim();
    }
    await _prefs.setString(_kNotes, jsonEncode(map));
  }

  static List<int> get openedSurahs {
    final raw = _prefs.getStringList(_kOpenedSurahs) ?? const [];
    return raw.map((e) => int.tryParse(e) ?? 0).where((n) => n > 0).toList();
  }

  static Future<void> markSurahOpened(int surahNumber) async {
    final set = openedSurahs.toSet()..add(surahNumber);
    await _prefs.setStringList(
      _kOpenedSurahs,
      set.map((e) => e.toString()).toList(),
    );
    await _recordActivity();
  }

  static int get points => _prefs.getInt(_kPoints) ?? 0;

  static Future<void> setPoints(int value) async {
    final safe = value < 0 ? 0 : value;
    await _prefs.setInt(_kPoints, safe);
  }

  static Future<void> addPoints(int delta) async {
    if (delta <= 0) return;
    await _prefs.setInt(_kPoints, points + delta);
    await _recordActivity(pointsDelta: delta);
  }

  static int get streak => _prefs.getInt(_kStreak) ?? 0;
  static int get streakDays => streak;

  static int get activeDaysCount {
    final days = _prefs.getStringList(_kActiveDays);
    if (days != null && days.isNotEmpty) return days.length;
    return streak > 0 ? streak : 0;
  }

  static int get listeningMinutes => _prefs.getInt(_kListeningMinutes) ?? 0;
  static Future<void> addListeningMinutes(int mins) async {
    if (mins <= 0) return;
    await _prefs.setInt(_kListeningMinutes, listeningMinutes + mins);
    await _recordActivity(minutesDelta: mins);
  }

  static int get lastQuizScore => _prefs.getInt(_kLastQuizScore) ?? 0;
  static Future<void> setLastQuizScore(int score) async {
    final safe = score < 0 ? 0 : score;
    await _prefs.setInt(_kLastQuizScore, safe);
    await _recordActivity(quizDelta: safe);
  }

  static int get lastSurah => _prefs.getInt(_kLastSurah) ?? 0;
  static int get fromAyah => _prefs.getInt(_kFromAyah) ?? 1;
  static int get toAyah => _prefs.getInt(_kToAyah) ?? 1;

  static Future<void> setReadingRange({
    required int surahNumber,
    required int fromAyah,
    required int toAyah,
  }) async {
    await _prefs.setInt(_kLastSurah, surahNumber);
    await _prefs.setInt(_kFromAyah, fromAyah);
    await _prefs.setInt(_kToAyah, toAyah);
    await markSurahOpened(surahNumber);
  }

  static Future<void> setLastPosition({
    required int surah,
    required int fromAyah,
    required int toAyah,
  }) async {
    await setReadingRange(surahNumber: surah, fromAyah: fromAyah, toAyah: toAyah);
  }

 static List<Map<String, dynamic>> getLast7DaysActivity() {
    Map<String, dynamic> activityMap = {};
    final raw = _prefs.getString(_kDailyActivity);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          activityMap = decoded;
        }
      } catch (_) {}
    }

    final now = DateTime.now();
    final values = <Map<String, dynamic>>[];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = _dayKey(date);
      final entry = activityMap[key] is Map
          ? Map<String, dynamic>.from(activityMap[key] as Map)
          : const <String, dynamic>{};

      values.add({
        'date': key,
        'day': date.day,
        'points': (entry['points'] as int?) ?? 0,
        'minutes': (entry['minutes'] as int?) ?? 0,
        'quiz': (entry['quiz'] as int?) ?? 0,
        'ayahs': (entry['ayahs'] as int?) ?? 0,
        'actions': (entry['actions'] as int?) ?? 0,
      });
    }
    return values;
  }

  static Future<void> resetAllData() async {
    final keepOnboarding = onboardingDone;
    final keepDark = isDark;
    final keepFont = fontSize;
    final keepReciter = reciterCode;
    final keepName = userName;
    final keepGoal = dailyGoal;

    await _prefs.clear();

    await setOnboardingDone(keepOnboarding);
    await setIsDark(keepDark);
    await setFontSize(keepFont);
    await setReciterCode(keepReciter);
    if (keepName.isNotEmpty) await setUserName(keepName);
    await setDailyGoal(keepGoal);
  }
}
