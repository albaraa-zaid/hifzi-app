import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyUserName = 'hifzi_user_name';
  static const String _keyOnboardingDone = 'hifzi_onboarding_done';
  static const String _keyDailyGoal = 'hifzi_daily_goal';
  static const String _keyReciterId = 'hifzi_reciter_id';
  static const String _keyDarkMode = 'hifzi_dark_mode';
  static const String _keyFontSize = 'hifzi_font_size';

  // تقدم حقيقي (يبدأ من الصفر دائماً)
  static const String _keySavedAyahs = 'hifzi_saved_ayahs'; // قائمة "surah:ayah"
  static const String _keyFavorites = 'hifzi_favorites'; // قائمة "surah:ayah"
  static const String _keyNotes = 'hifzi_notes_map'; // JSON {"surah:ayah": "note"}
  static const String _keyActiveDays = 'hifzi_active_days'; // قائمة "YYYY-MM-DD"
  static const String _keyListeningSeconds = 'hifzi_listening_seconds';
  static const String _keyDailySecondsMap = 'hifzi_daily_seconds_map'; // JSON {"YYYY-MM-DD": sec}
  static const String _keyDailySavedMap = 'hifzi_daily_saved_map'; // JSON {"YYYY-MM-DD": count}
  static const String _keyLastSurah = 'hifzi_last_surah';
  static const String _keyLastAyah = 'hifzi_last_ayah';
  static const String _keyLastQuizScore = 'hifzi_last_quiz_score';
  static const String _keyQuizPoints = 'hifzi_quiz_points';

  static String _todayKey([DateTime? dt]) {
    final now = dt ?? DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  // --- الهوية والإعدادات ---
  static Future<String> getUserName() async {
    final p = await _prefs();
    return (p.getString(_keyUserName) ?? '').trim();
  }

  static Future<void> setUserName(String name) async {
    final p = await _prefs();
    await p.setString(_keyUserName, name.trim());
  }

  static Future<bool> isOnboardingDone() async {
    final p = await _prefs();
    return p.getBool(_keyOnboardingDone) ?? false;
  }

  static Future<void> setOnboardingDone(bool value) async {
    final p = await _prefs();
    await p.setBool(_keyOnboardingDone, value);
  }

  static Future<int> getDailyGoal() async {
    final p = await _prefs();
    final v = p.getInt(_keyDailyGoal) ?? 5;
    return v <= 0 ? 5 : v;
  }

  static Future<void> setDailyGoal(int goal) async {
    final p = await _prefs();
    await p.setInt(_keyDailyGoal, goal.clamp(1, 100));
  }

  static Future<String> getReciterId() async {
    final p = await _prefs();
    return p.getString(_keyReciterId) ?? 'ar.alafasy';
  }

  static Future<void> setReciterId(String id) async {
    final p = await _prefs();
    await p.setString(_keyReciterId, id);
  }

  static Future<bool> getDarkMode() async {
    final p = await _prefs();
    return p.getBool(_keyDarkMode) ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    final p = await _prefs();
    await p.setBool(_keyDarkMode, value);
  }

  static Future<double> getFontSize() async {
    final p = await _prefs();
    return (p.getDouble(_keyFontSize) ?? 26.0).clamp(18.0, 44.0);
  }

  static Future<void> setFontSize(double size) async {
    final p = await _prefs();
    await p.setDouble(_keyFontSize, size.clamp(18.0, 44.0));
  }

  // --- آخر موضع قراءة ---
  static Future<void> setLastPosition(int surah, int ayah) async {
    final p = await _prefs();
    await p.setInt(_keyLastSurah, surah);
    await p.setInt(_keyLastAyah, ayah);
  }

  static Future<({int surah, int ayah})> getLastPosition() async {
    final p = await _prefs();
    return (
      surah: p.getInt(_keyLastSurah) ?? 1,
      ayah: p.getInt(_keyLastAyah) ?? 1,
    );
  }

  // --- تسجيل يوم نشط فعلي ---
  static Future<void> _markActiveDay(SharedPreferences p, String day) async {
    final days = (p.getStringList(_keyActiveDays) ?? <String>[]).toSet();
    days.add(day);
    await p.setStringList(_keyActiveDays, days.toList()..sort());
  }

  // --- الآيات المحفوظة فعلياً ---
  static Future<Set<String>> getSavedAyahKeys() async {
    final p = await _prefs();
    return (p.getStringList(_keySavedAyahs) ?? const <String>[]).toSet();
  }

  static Future<bool> isAyahSaved(int surah, int ayah) async {
    final keys = await getSavedAyahKeys();
    return keys.contains('$surah:$ayah');
  }

  static Future<bool> toggleSavedAyah(int surah, int ayah) async {
    final p = await _prefs();
    final key = '$surah:$ayah';
    final set = (p.getStringList(_keySavedAyahs) ?? <String>[]).toSet();
    final today = _todayKey();

    final dailySaved = _decodeIntMap(p.getString(_keyDailySavedMap));
    final currentTodaySaved = dailySaved[today] ?? 0;

    bool nowSaved;
    if (set.contains(key)) {
      set.remove(key);
      nowSaved = false;
      if (currentTodaySaved > 0) {
        dailySaved[today] = currentTodaySaved - 1;
      }
    } else {
      set.add(key);
      nowSaved = true;
      dailySaved[today] = currentTodaySaved + 1;
      await _markActiveDay(p, today);
    }

    await p.setStringList(_keySavedAyahs, set.toList()..sort());
    await p.setString(_keyDailySavedMap, json.encode(dailySaved));
    return nowSaved;
  }

  static Future<void> markRangeSaved(int surah, int fromAyah, int toAyah) async {
    if (fromAyah > toAyah) return;
    final p = await _prefs();
    final set = (p.getStringList(_keySavedAyahs) ?? <String>[]).toSet();
    final today = _todayKey();
    final dailySaved = _decodeIntMap(p.getString(_keyDailySavedMap));
    int added = 0;

    for (int a = fromAyah; a <= toAyah; a++) {
      final k = '$surah:$a';
      if (set.add(k)) added++;
    }

    if (added > 0) {
      dailySaved[today] = (dailySaved[today] ?? 0) + added;
      await _markActiveDay(p, today);
      await p.setStringList(_keySavedAyahs, set.toList()..sort());
      await p.setString(_keyDailySavedMap, json.encode(dailySaved));
    }
  }

  static Future<int> getTodaySavedCount() async {
    final p = await _prefs();
    final map = _decodeIntMap(p.getString(_keyDailySavedMap));
    return map[_todayKey()] ?? 0;
  }

  // --- المفضلة ---
  static Future<Set<String>> getFavorites() async {
    final p = await _prefs();
    return (p.getStringList(_keyFavorites) ?? const <String>[]).toSet();
  }

  static Future<bool> toggleFavorite(int surah, int ayah) async {
    final p = await _prefs();
    final key = '$surah:$ayah';
    final set = (p.getStringList(_keyFavorites) ?? <String>[]).toSet();
    final added = set.add(key);
    if (!added) set.remove(key);
    await p.setStringList(_keyFavorites, set.toList()..sort());
    return added;
  }

  // --- الملاحظات ---
  static Future<String> getNote(int surah, int ayah) async {
    final p = await _prefs();
    final map = _decodeStringMap(p.getString(_keyNotes));
    return map['$surah:$ayah'] ?? '';
  }

  static Future<void> saveNote(int surah, int ayah, String note) async {
    final p = await _prefs();
    final map = _decodeStringMap(p.getString(_keyNotes));
    final key = '$surah:$ayah';
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      map.remove(key);
    } else {
      map[key] = trimmed;
      await _markActiveDay(p, _todayKey());
    }
    await p.setString(_keyNotes, json.encode(map));
  }

  // --- وقت الاستماع الفعلي (بالثواني) ---
  static Future<void> addListeningSeconds(int seconds) async {
    if (seconds <= 0) return;
    final p = await _prefs();
    final today = _todayKey();

    final total = (p.getInt(_keyListeningSeconds) ?? 0) + seconds;
    final dailySec = _decodeIntMap(p.getString(_keyDailySecondsMap));
    dailySec[today] = (dailySec[today] ?? 0) + seconds;

    await p.setInt(_keyListeningSeconds, total);
    await p.setString(_keyDailySecondsMap, json.encode(dailySec));
    await _markActiveDay(p, today);
  }

  static Future<int> getListeningMinutes() async {
    final p = await _prefs();
    final sec = p.getInt(_keyListeningSeconds) ?? 0;
    return sec ~/ 60;
  }

  // --- الاختبارات ---
  static Future<void> recordQuizResult({
    required int scorePercent,
    required int earnedPoints,
  }) async {
    final p = await _prefs();
    await p.setInt(_keyLastQuizScore, scorePercent.clamp(0, 100));
    final currentPts = p.getInt(_keyQuizPoints) ?? 0;
    await p.setInt(_keyQuizPoints, currentPts + (earnedPoints < 0 ? 0 : earnedPoints));
    if (earnedPoints > 0) {
      await _markActiveDay(p, _todayKey());
    }
  }

  static Future<({int lastScore, int points})> getQuizStats() async {
    final p = await _prefs();
    return (
      lastScore: p.getInt(_keyLastQuizScore) ?? 0,
      points: p.getInt(_keyQuizPoints) ?? 0,
    );
  }

  // --- السلسلة والأيام النشطة والنشاط الأسبوعي ---
  static Future<int> getActiveDaysCount() async {
    final p = await _prefs();
    return (p.getStringList(_keyActiveDays) ?? const <String>[]).length;
  }

  static Future<int> getStreakDays() async {
    final p = await _prefs();
    final days = (p.getStringList(_keyActiveDays) ?? const <String>[]).toSet();
    if (days.isEmpty) return 0;

    final today = DateTime.now();
    final todayKey = _todayKey(today);
    final yesterdayKey = _todayKey(today.subtract(const Duration(days: 1)));

    // إذا لم يكن هناك نشاط اليوم ولا أمس، السلسلة 0
    if (!days.contains(todayKey) && !days.contains(yesterdayKey)) {
      return 0;
    }

    DateTime cursor = days.contains(todayKey)
        ? today
        : today.subtract(const Duration(days: 1));
    int streak = 0;
    while (days.contains(_todayKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// يعيد دقائق النشاط لآخر 7 أيام مرتبة من الأقدم إلى الأحدث
  static Future<List<int>> getLast7DaysMinutes() async {
    final p = await _prefs();
    final dailySec = _decodeIntMap(p.getString(_keyDailySecondsMap));
    final now = DateTime.now();
    final result = <int>[];
    for (int i = 6; i >= 0; i--) {
      final key = _todayKey(now.subtract(Duration(days: i)));
      result.add((dailySec[key] ?? 0) ~/ 60);
    }
    return result;
  }

  // --- إعادة ضبط حقيقية بالكامل ---
  static Future<void> resetProgressOnly() async {
    final p = await _prefs();
    await p.remove(_keySavedAyahs);
    await p.remove(_keyFavorites);
    await p.remove(_keyNotes);
    await p.remove(_keyActiveDays);
    await p.remove(_keyListeningSeconds);
    await p.remove(_keyDailySecondsMap);
    await p.remove(_keyDailySavedMap);
    await p.remove(_keyLastQuizScore);
    await p.remove(_keyQuizPoints);
  }

  static Map<String, int> _decodeIntMap(String? raw) {
    if (raw == null || raw.isEmpty) return <String, int>{};
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map) return <String, int>{};
      final out = <String, int>{};
      decoded.forEach((k, v) {
        final parsed = v is int ? v : int.tryParse('$v');
        if (parsed != null) out['$k'] = parsed;
      });
      return out;
    } catch (_) {
      return <String, int>{};
    }
  }

  static Map<String, String> _decodeStringMap(String? raw) {
    if (raw == null || raw.isEmpty) return <String, String>{};
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map) return <String, String>{};
      return decoded.map((k, v) => MapEntry('$k', '$v'));
    } catch (_) {
      return <String, String>{};
    }
  }
}
