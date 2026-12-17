import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/surah_model.dart';

class QuranService {
  static const String textEdition = 'quran-uthmani';
  static List<Surah>? _cache;
  static String? lastError;

  static Future<List<Surah>> loadQuran({bool forceReload = false}) async {
    if (!forceReload && _cache != null && _cache!.isNotEmpty) {
      return _cache!;
    }
    lastError = null;

    try {
      final raw = await rootBundle.loadString('assets/quran.json');
      if (raw.trim().isEmpty) {
        lastError =
            'ملف assets/quran.json فارغ (0 بايت). تحقق من خطوة التنزيل في build.yml.';
        return [];
      }

      final decoded = json.decode(raw);
      List<dynamic> surahList;

      if (decoded is Map<String, dynamic>) {
        final data = decoded['data'];
        if (data is Map<String, dynamic> && data['surahs'] is List) {
          surahList = data['surahs'] as List<dynamic>;
        } else if (decoded['surahs'] is List) {
          surahList = decoded['surahs'] as List<dynamic>;
        } else {
          lastError =
              'بنية assets/quran.json غير مطابقة للصيغة المتوقعة (data.surahs). المفاتيح: ${decoded.keys.join(', ')}';
          return [];
        }
      } else if (decoded is List) {
        surahList = decoded;
      } else {
        lastError = 'نوع البيانات داخل assets/quran.json غير صالح.';
        return [];
      }

      if (surahList.isEmpty) {
        lastError = 'قائمة السور داخل assets/quran.json فارغة.';
        return [];
      }

      _cache = surahList
          .map((e) => Surah.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      return _cache!;
    } on FlutterError catch (e) {
      lastError = 'تعذر العثور على assets/quran.json في حزمة التطبيق:\n${e.message}';
      return [];
    } on FormatException catch (e) {
      lastError = 'خطأ في صيغة JSON داخل assets/quran.json:\n${e.message}';
      return [];
    } catch (e) {
      lastError = 'خطأ تشخيصي غير متوقع أثناء تحميل المصحف:\n$e';
      return [];
    }
  }
}
