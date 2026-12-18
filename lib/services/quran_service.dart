import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/surah_model.dart';

class QuranService {
  static List<Surah>? _cache;
  static String? lastError;

  static Future<List<Surah>> loadQuran() async {
    if (_cache != null && _cache!.isNotEmpty) {
      return _cache!;
    }

    try {
      lastError = null;
      final rawJson = await rootBundle.loadString('assets/quran.json');
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      final data = decoded['data'] as Map<String, dynamic>?;
      final surahsJson = data?['surahs'] as List<dynamic>?;

      if (surahsJson == null || surahsJson.isEmpty) {
        lastError = 'ملف assets/quran.json لا يحتوي على قائمة surahs صالحة.';
        return const <Surah>[];
      }

      final surahs = surahsJson
          .map((item) => Surah.fromJson(item as Map<String, dynamic>))
          .toList();

      _cache = surahs;
      return surahs;
    } on FlutterError catch (e) {
      lastError = 'تعذر العثور على assets/quran.json: ${e.message}';
      return const <Surah>[];
    } catch (e) {
      lastError = 'خطأ أثناء قراءة أو تحليل assets/quran.json: $e';
      return const <Surah>[];
    }
  }
}
