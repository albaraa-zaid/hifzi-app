import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

class QuranService {
  static final QuranService _instance = QuranService._internal();
  factory QuranService() => _instance;
  QuranService._internal();

  List<dynamic>? _cachedSurahs;
  List<dynamic>? _cachedTafsirSurahs;

  // 1. تحميل سور وآيات القرآن الكريم من assets/quran.json
  Future<List<dynamic>> loadQuranData() async {
    if (_cachedSurahs != null) return _cachedSurahs!;
    try {
      final jsonString = await rootBundle.loadString('assets/quran.json');
      final Map<String, dynamic> decoded = json.decode(jsonString);
      _cachedSurahs = decoded['data']['surahs'] as List<dynamic>;
      return _cachedSurahs!;
    } catch (e) {
      throw Exception('فشل تحميل بيانات المصحف: $e');
    }
  }

  // 2. تحميل بيانات التفسير الميسر من assets/tafsir.json
  Future<List<dynamic>> _loadTafsirData() async {
    if (_cachedTafsirSurahs != null) return _cachedTafsirSurahs!;
    try {
      final jsonString = await rootBundle.loadString('assets/tafsir.json');
      final Map<String, dynamic> decoded = json.decode(jsonString);
      _cachedTafsirSurahs = decoded['data']['surahs'] as List<dynamic>;
      return _cachedTafsirSurahs!;
    } catch (e) {
      return [];
    }
  }

  // 3. جلب التفسير الميسر لآية محددة (يعمل Offline أولاً، ثم Online كاحتياط)
  Future<String> getAyahTafsir(int surahNumber, int ayahNumber) async {
    try {
      final tafsirSurahs = await _loadTafsirData();
      if (tafsirSurahs.isNotEmpty && surahNumber >= 1 && surahNumber <= 114) {
        final surah = tafsirSurahs[surahNumber - 1];
        final ayahs = surah['ayahs'] as List<dynamic>;
        if (ayahNumber >= 1 && ayahNumber <= ayahs.length) {
          final text = ayahs[ayahNumber - 1]['text'];
          if (text != null && text.toString().isNotEmpty) {
            return text.toString();
          }
        }
      }
    } catch (_) {}

    // خطة احتياطية عبر الإنترنت إذا لم يتوفر الملف المحلي
    try {
      final url = Uri.parse(
          'https://alquran.cloud');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data']['text'] ?? 'لم يتم العثور على التفسير.';
      }
    } catch (_) {}

    return 'تعذر تحميل التفسير الميسر حالياً.';
  }
}
