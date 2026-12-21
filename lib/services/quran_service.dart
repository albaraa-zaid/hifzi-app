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


  static const String _quranUrl =
      'https://api.alquran.cloud/v1/quran/quran-uthmani';
  static const String _tafsirUrl =
      'https://api.alquran.cloud/v1/quran/ar.muyassar';
  static const String _translationUrl =
      'https://api.alquran.cloud/v1/quran/en.sahih';

  static void clearCache() {
    _cachedSurahs = null;
    lastError = null;
  }

  static Future<File> _cacheFile(String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$fileName');
  }

  static Map<int, Map<int, String>> _extractTextIndex(String rawJson) {
    final decoded = json.decode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('صيغة JSON غير متوقعة');
    }

    final map = Map<String, dynamic>.from(decoded);
    final data = map['data'];
    final surahs = (data is Map ? data['surahs'] : map['surahs']) as List?;
    if (surahs == null || surahs.length != 114) {
      throw FormatException('عدد السور غير مكتمل: ${surahs?.length ?? 0}');
    }

    final index = <int, Map<int, String>>{};
    for (final s in surahs) {
      if (s is! Map) continue;
      final sMap = Map<String, dynamic>.from(s);
      final sNum = sMap['number'] is int
          ? sMap['number'] as int
          : int.tryParse('${sMap['number']}') ?? 0;
      final ayahs = (sMap['ayahs'] as List?) ?? const [];
      final ayahMap = <int, String>{};
      for (final a in ayahs) {
        if (a is! Map) continue;
        final aMap = Map<String, dynamic>.from(a);
        final aNum = aMap['numberInSurah'] is int
            ? aMap['numberInSurah'] as int
            : int.tryParse('${aMap['numberInSurah'] ?? aMap['number']}') ?? 0;
        final text = (aMap['text'] ?? '').toString().trim();
        if (aNum > 0 && text.isNotEmpty) {
          ayahMap[aNum] = text;
        }
      }
      if (sNum > 0) {
        index[sNum] = ayahMap;
      }
    }
    return index;
  }

  static Future<String?> _readValidFile(String fileName) async {
    try {
      final file = await _cacheFile(fileName);
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      _extractTextIndex(content);
      return content;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _fetchAndSave(String url, String fileName) async {
    try {
      final res =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 25));
      if (res.statusCode != 200) return null;
      final body = res.body;
      _extractTextIndex(body);
      final file = await _cacheFile(fileName);
      await file.writeAsString(body, flush: true);
      return body;
    } catch (_) {
      return null;
    }
  }

  static Future<List<Surah>> loadQuran({bool forceReload = false}) async {
    if (!forceReload && _cachedSurahs != null && _cachedSurahs!.length == 114) {
      return _cachedSurahs!;
    }

    lastError = null;
    final errors = <String>[];

    String? quranJson;
    try {
      final asset = await rootBundle
          .loadString('assets/quran.json')
          .timeout(const Duration(seconds: 8));
      _extractTextIndex(asset);
      quranJson = asset;
    } catch (e) {
      errors.add('AssetQuran: $e');
    }

    quranJson ??= await _readValidFile('quran_cache.json');
    quranJson ??= await _fetchAndSave(_quranUrl, 'quran_cache.json');

    if (quranJson == null) {
      lastError = errors.isEmpty
          ? 'تعذر تحميل نص المصحف (114 سورة).'
          : errors.join(' | ');
      throw StateError(lastError!);
    }

    String? tafsirJson;
    try {
      final assetTafsir = await rootBundle
          .loadString('assets/tafsir.json')
          .timeout(const Duration(seconds: 8));
      _extractTextIndex(assetTafsir);
      tafsirJson = assetTafsir;
    } catch (_) {}
    tafsirJson ??= await _readValidFile('tafsir_cache.json');
    tafsirJson ??= await _fetchAndSave(_tafsirUrl, 'tafsir_cache.json');

    String? translationJson;
    translationJson ??= await _readValidFile('translation_cache.json');
    translationJson ??=
        await _fetchAndSave(_translationUrl, 'translation_cache.json');

    final decoded = json.decode(quranJson) as Map<String, dynamic>;
    final data = decoded['data'] as Map<String, dynamic>;
    final rawSurahs = (data['surahs'] as List)
    .map((e) => Map<String, dynamic>.from(e as Map))
    .toList();

    final tafsirIndex =
        tafsirJson != null ? _extractTextIndex(tafsirJson) : const <int, Map<int, String>>{};
    final translationIndex = translationJson != null
        ? _extractTextIndex(translationJson)
        : const <int, Map<int, String>>{};

    final result = <Surah>[];
    for (final rawSurah in rawSurahs) {
      final surah = Surah.fromJson(Map<String, dynamic>.from(rawSurah));
      final sTafsir = tafsirIndex[surah.number] ?? const <int, String>{};
      final sTrans = translationIndex[surah.number] ?? const <int, String>{};

      final enrichedAyahs = surah.ayahs.map((ayah) {
        return ayah.copyWith(
          tafsir: sTafsir[ayah.number] ?? ayah.tafsir,
          translation: sTrans[ayah.number] ?? ayah.translation,
        );
      }).toList();

      result.add(
        Surah(
          number: surah.number,
          name: surah.name,
          englishName: surah.englishName,
          revelationType: surah.revelationType,
          ayahs: enrichedAyahs,
        ),
      );
    }

    _cachedSurahs = result;
    return result;
  }

  static List<Surah> get surahs => _cachedSurahs ?? const [];
}
