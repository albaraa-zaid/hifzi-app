import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/surah_model.dart';

class QuranService {
  static List<Surah>? _cachedSurahs;

  static Future<List<Surah>> loadQuran() async {
    if (_cachedSurahs != null && _cachedSurahs!.isNotEmpty) {
      return _cachedSurahs!;
    }

    // 1. تحميل النص العثماني الأساسي
    final quranString = await rootBundle.loadString('assets/quran.json');
    final Map<String, dynamic> quranJson = json.decode(quranString);
    final List<dynamic> rawSurahs = quranJson['data']['surahs'] as List<dynamic>;

    // 2. محاولة تحميل التفسير الميسر المحلي (assets/tafsir.json) ودمجه مع الآيات
    List<dynamic> tafsirSurahs = [];
    try {
      final tafsirString = await rootBundle.loadString('assets/tafsir.json');
      final Map<String, dynamic> tafsirJson = json.decode(tafsirString);
      tafsirSurahs = tafsirJson['data']['surahs'] as List<dynamic>;
    } catch (_) {
      tafsirSurahs = [];
    }

    final List<Surah> result = [];

    for (int sIdx = 0; sIdx < rawSurahs.length; sIdx++) {
      final surahMap = Map<String, dynamic>.from(rawSurahs[sIdx] as Map);
      final rawAyahs = (surahMap['ayahs'] as List?) ?? [];

      List<dynamic> tafsirAyahs = [];
      if (sIdx < tafsirSurahs.length) {
        final tSurah = tafsirSurahs[sIdx] as Map<String, dynamic>;
        tafsirAyahs = (tSurah['ayahs'] as List?) ?? [];
      }

      final List<Map<String, dynamic>> mergedAyahs = [];
      for (int aIdx = 0; aIdx < rawAyahs.length; aIdx++) {
        final ayahMap = Map<String, dynamic>.from(rawAyahs[aIdx] as Map);
        if (aIdx < tafsirAyahs.length) {
          final tText = tafsirAyahs[aIdx]['text'];
          if (tText != null && tText.toString().trim().isNotEmpty) {
            ayahMap['tafsir'] = tText.toString().trim();
          }
        }
        mergedAyahs.add(ayahMap);
      }

      surahMap['ayahs'] = mergedAyahs;
      result.add(Surah.fromJson(surahMap));
    }

    _cachedSurahs = result;
    return result;
  }

  static List<Surah> get surahs => _cachedSurahs ?? [];
}
