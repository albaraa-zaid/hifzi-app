import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/surah_model.dart';

class QuranService {
  static List<Surah>? _cachedSurahs;
  static String? lastError;

  static void clearCache() {
    _cachedSurahs = null;
    lastError = null;
  }

  static Future<List<Surah>> loadQuran({bool forceReload = false}) async {
    if (!forceReload && _cachedSurahs != null && _cachedSurahs!.isNotEmpty) {
      return _cachedSurahs!;
    }

    lastError = null;

    try {
      // 1. تحميل النص العثماني الأساسي
      final quranString = await rootBundle.loadString('assets/quran.json');
      final decodedQuran = json.decode(quranString);
      if (decodedQuran is! Map<String, dynamic>) {
        throw const FormatException('صيغة ملف المصحف غير متوقعة');
      }

      final dataMap = decodedQuran['data'];
      final List<dynamic> rawSurahs = dataMap is Map<String, dynamic>
          ? (dataMap['surahs'] as List<dynamic>? ?? const [])
          : (decodedQuran['surahs'] as List<dynamic>? ?? const []);

      if (rawSurahs.isEmpty) {
        throw const FormatException('ملف المصحف لا يحتوي على سور');
      }

      // 2. محاولة تحميل التفسير الميسر المحلي ودمجه مع الآيات
      List<dynamic> tafsirSurahs = const [];
      try {
        final tafsirString = await rootBundle.loadString('assets/tafsir.json');
        final decodedTafsir = json.decode(tafsirString);
        if (decodedTafsir is Map<String, dynamic>) {
          final tData = decodedTafsir['data'];
          tafsirSurahs = tData is Map<String, dynamic>
              ? (tData['surahs'] as List<dynamic>? ?? const [])
              : (decodedTafsir['surahs'] as List<dynamic>? ?? const []);
        }
      } catch (_) {
        tafsirSurahs = const [];
      }

      final List<Surah> result = [];

      for (int sIdx = 0; sIdx < rawSurahs.length; sIdx++) {
        final rawSurah = rawSurahs[sIdx];
        if (rawSurah is! Map) continue;

        final surahMap = Map<String, dynamic>.from(rawSurah);
        final rawAyahs = (surahMap['ayahs'] as List?) ?? const [];

        List<dynamic> tafsirAyahs = const [];
        if (sIdx < tafsirSurahs.length && tafsirSurahs[sIdx] is Map) {
          final tSurah = Map<String, dynamic>.from(tafsirSurahs[sIdx] as Map);
          tafsirAyahs = (tSurah['ayahs'] as List?) ?? const [];
        }

        final List> mergedAyahs = [];
        for (int aIdx = 0; aIdx < rawAyahs.length; aIdx++) {
          final rawAyah = rawAyahs[aIdx];
          if (rawAyah is! Map) continue;

          final ayahMap = Map<String, dynamic>.from(rawAyah);
          if (aIdx < tafsirAyahs.length && tafsirAyahs[aIdx] is Map) {
            final tAyah = Map<String, dynamic>.from(tafsirAyahs[aIdx] as Map);
            final tText = tAyah['text'];
            if (tText != null && tText.toString().trim().isNotEmpty) {
              ayahMap['tafsir'] = tText.toString().trim();
            }
          }
          mergedAyahs.add(ayahMap);
        }

        surahMap['ayahs'] = mergedAyahs;
        result.add(Surah.fromJson(surahMap));
      }

      if (result.isEmpty) {
        throw const FormatException('تعذر تحويل بيانات السور');
      }

      _cachedSurahs = result;
      return result;
    } catch (e) {
      lastError = e.toString();
      rethrow;
    }
  }

  static List<Surah> get surahs => _cachedSurahs ?? const [];
}
