import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static const String _keyOnboardingDone = 'onboarding_done';
  static const String _keyIsDark = 'is_dark';
  static const String _keyFontSize = 'font_size';
  static const String _keyReciterCode = 'reciter_code';
  static const String _keyRemindersEnabled = 'reminders_enabled';
  static const String _keyReminderTime = 'reminder_time';
  static const String _keyPoints = 'points';
  static const String _keyStreak = 'streak';
  static const String _keyListeningMinutes = 'listening_minutes';
  static const String _keyLastSurah = 'last_surah';
  static const String _keyFromAyah = 'from_ayah';
  static const String _keyToAyah = 'to_ayah';
  static const String _keyLastQuizScore = 'last_quiz_score';
  static const String _keyMemorizedAyahs = 'memorized_ayahs';
  static const String _keyFavorites = 'favorites';
  static const String _keyActivityLog = 'activity_log';
  static const String _keyNotePrefix = 'note_';

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get _p {
    final p = _prefs;
    if (p == null) {
      throw StateError('StorageService.init() must be called before use.');
    }
    return p;
  }

  // Onboarding
  static bool get onboardingDone => _p.getBool(_keyOnboardingDone) ?? false;
  static Future<void> setOnboardingDone(bool value) =>
      _p.setBool(_keyOnboardingDone, value);

  // Theme & Typography
  static bool get isDark => _p.getBool(_keyIsDark) ?? false;
  static Future<void> setIsDark(bool value) => _p.setBool(_keyIsDark, value);

  static double get fontSize => _p.getDouble(_keyFontSize) ?? 24.0;
  static Future<void> setFontSize(double value) =>
      _p.setDouble(_keyFontSize, value);

  // Reciter
  static String get reciterCode =>
      _p.getString(_keyReciterCode) ?? 'ar.alafasy';
  static Future<void> setReciterCode(String code) =>
      _p.setString(_keyReciterCode, code);

  // Reminders
  static bool get remindersEnabled => _p.getBool(_keyRemindersEnabled) ?? false;
  static Future<void> setRemindersEnabled(bool value) =>
      _p.setBool(_keyRemindersEnabled, value);

  static String get reminderTime => _p.getString(_keyReminderTime) ?? '20:00';
  static Future<void> setReminderTime(String value) =>
      _p.setString(_keyReminderTime, value);

  // Progress & Stats (Golden Rule: starts at 0)
  static int get points => _p.getInt(_keyPoints) ?? 0;
  static Future<void> setPoints(int value) =>
      _p.setInt(_keyPoints, value < 0 ? 0 : value);

  static int get streak => _p.getInt(_keyStreak) ?? 0;
  static Future<void> setStreak(int value) =>
      _p.setInt(_keyStreak, value < 0 ? 0 : value);

  static int get listeningMinutes => _p.getInt(_keyListeningMinutes) ?? 0;
  static Future<void> addListeningMinutes(int minutes) async {
    if (minutes <= 0) return;
    await _p.setInt(_keyListeningMinutes, listeningMinutes + minutes);
    await recordTodayActivity(minutesDelta: minutes);
  }

  static int get lastSurah => _p.getInt(_keyLastSurah) ?? 0;
  static int get fromAyah => _p.getInt(_keyFromAyah) ?? 1;
  static int get toAyah => _p.getInt(_keyToAyah) ?? 1;

  static Future<void> setReadingRange({
    required int surahNumber,
    required int fromAyah,
    required int toAyah,
  }) async {
    await _p.setInt(_keyLastSurah, surahNumber);
    await _p.setInt(_keyFromAyah, fromAyah);
    await _p.setInt(_keyToAyah, toAyah);
  }

  static String get lastQuizScore => _p.getString(_keyLastQuizScore) ?? '—';
  static Future<void> setLastQuizScore(String score) =>
      _p.setString(_keyLastQuizScore, score);

  // Memorized Ayahs ("surah:ayah")
  static List<String> get memorizedAyahs =>
      _p.getStringList(_keyMemorizedAyahs) ?? const [];

  static Future<void> toggleMemorized(int surahNumber, int ayahNumber) async {
    final key = '$surahNumber:$ayahNumber';
    final list = List<String>.from(memorizedAyahs);
    if (list.contains(key)) {
      list.remove(key);
    } else {
      list.add(key);
      await setPoints(points + 5);
      await recordTodayActivity(ayahsDelta: 1);
    }
    await _p.setStringList(_keyMemorizedAyahs, list);
  }

  // Favorites ("surah")
  static List<String> get favorites => _p.getStringList(_keyFavorites) ?? const [];

  static Future<void> toggleFavorite(int surahNumber) async {
    final key = '$surahNumber';
    final list = List<String>.from(favorites);
    if (list.contains(key)) {
      list.remove(key);
    } else {
      list.add(key);
    }
    await _p.setStringList(_keyFavorites, list);
  }

  // Notes per ayah
  static String getNote(int surahNumber, int ayahNumber) =>
      _p.getString('$_keyNotePrefix${surahNumber}_$ayahNumber') ?? '';

  static Future<void> setNote(int surahNumber, int ayahNumber, String note) =>
      _p.setString('$_keyNotePrefix${surahNumber}_$ayahNumber', note);

  // Daily activity log ("YYYY-MM-DD:ayahs:minutes:quizzes")
  static List<String> get activityLog =>
      _p.getStringList(_keyActivityLog) ?? const [];

  static String _todayKey() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static Future<void> recordTodayActivity({
    int ayahsDelta = 0,
    int minutesDelta = 0,
    int quizDelta = 0,
  }) async {
    final today = _todayKey();
    final entries = List<String>.from(activityLog);
    int ayahs = 0;
    int minutes = 0;
    int quizzes = 0;
    int existingIndex = -1;

    for (int i = 0; i < entries.length; i++) {
      final parts = entries[i].split(':');
      if (parts.isNotEmpty && parts[0] == today) {
        existingIndex = i;
        ayahs = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
        minutes = parts.length > 2 ? (int.tryParse(parts[2]) ?? 0) : 0;
        quizzes = parts.length > 3 ? (int.tryParse(parts[3]) ?? 0) : 0;
        break;
      }
    }

    ayahs += ayahsDelta;
    minutes += minutesDelta;
    quizzes += quizDelta;

    final updated = '$today:$ayahs:$minutes:$quizzes';
    if (existingIndex >= 0) {
      entries[existingIndex] = updated;
    } else {
      entries.add(updated);
    }

    await _p.setStringList(_keyActivityLog, entries);
    if (streak == 0 && (ayahs > 0 || minutes > 0 || quizzes > 0)) {
      await setStreak(1);
    }
  }

  // Reset all data
  static Future<void> resetAllData() async {
    final keys = _p.getKeys().toList();
    for (final k in keys) {
      await _p.remove(k);
    }
    await _p.setBool(_keyOnboardingDone, true);
    await _p.setBool(_keyIsDark, false);
    await _p.setDouble(_keyFontSize, 24.0);
    await _p.setString(_keyReciterCode, 'ar.alafasy');
    await _p.setBool(_keyRemindersEnabled, false);
    await _p.setString(_keyReminderTime, '20:00');
    await _p.setInt(_keyPoints, 0);
    await _p.setInt(_keyStreak, 0);
    await _p.setInt(_keyListeningMinutes, 0);
    await _p.setInt(_keyLastSurah, 0);
    await _p.setInt(_keyFromAyah, 1);
    await _p.setInt(_keyToAyah, 1);
    await _p.setString(_keyLastQuizScore, '—');
    await _p.setStringList(_keyMemorizedAyahs, const []);
    await _p.setStringList(_keyFavorites, const []);
    await _p.setStringList(_keyActivityLog, const []);
  }
}
