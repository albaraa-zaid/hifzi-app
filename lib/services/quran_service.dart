import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/surah_model.dart';

class QuranService {
  static List<Surah>? _cachedSurahs;
  static String? lastError;

  static void clearCache() {
    _cachedSurahs = null;
    lastError = null;
  }

  static Future<File> _localCacheFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/quran_cache.json');
  }

  static List<Surah> _parseSurahsFromJsonString(String rawJson) {
    final decoded = json.decode(rawJson);
    List<dynamic> rawSurahs = const [];

    if (decoded is Map) {
      final map = Map<String, dynamic>.from(decoded);
      final data = map['data'];
      if (data is Map && data['surahs'] is List) {
        rawSurahs = data['surahs'] as List;
      } else if (map['surahs'] is List) {
        rawSurahs = map['surahs'] as List;
      }
    } else if (decoded is List) {
      rawSurahs = decoded;
    }

    final result = <Surah>[];
    for (final item in rawSurahs) {
      if (item is Map) {
        result.add(Surah.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    if (result.isEmpty) {
      throw const FormatException('بيانات المصحف فارغة أو غير صالحة');
    }
    return result;
  }

  static Future<List<Surah>> loadQuran({bool forceReload = false}) async {
    if (!forceReload && _cachedSurahs != null && _cachedSurahs!.isNotEmpty) {
      return _cachedSurahs!;
    }

    lastError = null;
    final errors = <String>[];

    // 1) المحاولة من الأصول المدمجة داخل التطبيق
    try {
      final assetString = await rootBundle
          .loadString('assets/quran.json')
          .timeout(const Duration(seconds: 8));
      final surahs = _parseSurahsFromJsonString(assetString);
      _cachedSurahs = surahs;
      return surahs;
    } catch (e) {
      errors.add('Assets: $e');
    }

    // 2) المحاولة من الكاش المحلي المحفوظ مسبقاً على الجهاز
    try {
      final file = await _localCacheFile();
      if (await file.exists()) {
        final localString = await file.readAsString();
        final surahs = _parseSurahsFromJsonString(localString);
        _cachedSurahs = surahs;
        return surahs;
      }
    } catch (e) {
      errors.add('Cache: $e');
    }

    // 3) خطة احتياطية: جلب النص العثماني من مصدر عام وحفظه محلياً
    try {
      final uri = Uri.parse('https://api.alquran.cloud/v1/quran/quran-uthmani');
      final response = await http.get(uri).timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final body = response.body;
      final surahs = _parseSurahsFromJsonString(body);

      try {
        final file = await _localCacheFile();
        await file.writeAsString(body, flush: true);
      } catch (_) {}

      _cachedSurahs = surahs;
      return surahs;
    } catch (e) {
      errors.add('Network: $e');
    }

    lastError = errors.join(' | ');
    throw StateError('تعذر تحميل المصحف: $lastError');
  }

  static List<Surah> get surahs => _cachedSurahs ?? const [];
}
