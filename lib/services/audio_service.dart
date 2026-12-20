import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'storage_service.dart';

class ReciterInfo {
  final String id;
  final String name;
  final String riwaya;
  final String everyAyahFolder;
  final String mp3QuranServer;

  const ReciterInfo({
    required this.id,
    required this.name,
    required this.riwaya,
    required this.everyAyahFolder,
    required this.mp3QuranServer,
  });
}

class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer player = AudioPlayer();

  Timer? _listenAccumulator;
  int _pendingSeconds = 0;

  static const List<ReciterInfo> reciters = [
    ReciterInfo(
      id: 'ar.alafasy',
      name: 'مشاري راشد العفاسي',
      riwaya: 'حفص عن عاصم',
      everyAyahFolder: 'Alafasy_128kbps',
      mp3QuranServer: 'https://server8.mp3quran.net/afs',
    ),
    ReciterInfo(
      id: 'ar.abdulbasit',
      name: 'عبد الباسط عبد الصمد',
      riwaya: 'حفص عن عاصم • مرتل',
      everyAyahFolder: 'Abdul_Basit_Murattal_192kbps',
      mp3QuranServer: 'https://server7.mp3quran.net/basit',
    ),
    ReciterInfo(
      id: 'ar.maher',
      name: 'ماهر المعيقلي',
      riwaya: 'حفص عن عاصم',
      everyAyahFolder: 'Maher_AlMuaiqly_128kbps',
      mp3QuranServer: 'https://server12.mp3quran.net/maher',
    ),
    ReciterInfo(
      id: 'ar.sudais',
      name: 'عبد الرحمن السديس',
      riwaya: 'حفص عن عاصم',
      everyAyahFolder: 'Sudais_192kbps',
      mp3QuranServer: 'https://server11.mp3quran.net/sds',
    ),
    ReciterInfo(
      id: 'ar.ghamdi',
      name: 'سعد الغامدي',
      riwaya: 'حفص عن عاصم',
      everyAyahFolder: 'Ghamadi_40kbps',
      mp3QuranServer: 'https://server7.mp3quran.net/s_gmd',
    ),
    ReciterInfo(
      id: 'ar.dosari',
      name: 'ياسر الدوسري',
      riwaya: 'حفص عن عاصم',
      everyAyahFolder: 'Yasser_Ad-Dussary_128kbps',
      mp3QuranServer: 'https://server11.mp3quran.net/yasser',
    ),
    ReciterInfo(
      id: 'ar.shatri',
      name: 'أبو بكر الشاطري',
      riwaya: 'حفص عن عاصم',
      everyAyahFolder: 'Abu_Bakr_Ash-Shaatree_128kbps',
      mp3QuranServer: 'https://server11.mp3quran.net/shatri',
    ),
  ];

  static ReciterInfo reciterById(String id) {
    return reciters.firstWhere(
      (r) => r.id == id,
      orElse: () => reciters.first,
    );
  }

  static List<String> surahUrls(String reciterId, int surahNumber) {
    final r = reciterById(reciterId);
    final s = surahNumber.toString().padLeft(3, '0');
    return [
      '${r.mp3QuranServer}/$s.mp3',
      'https://download.quranicaudio.com/quran/${r.everyAyahFolder.toLowerCase()}/$s.mp3',
    ];
  }

  static List<String> ayahUrls(String reciterId, int surahNumber, int ayahNumber) {
    final r = reciterById(reciterId);
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    return [
      'https://everyayah.com/data/${r.everyAyahFolder}/$s$a.mp3',
      'https://cdn.islamic.network/quran/audio/128/${r.id}/$s$a.mp3',
    ];
  }

  Future<File> _localSurahFile(String reciterId, int surahNumber) async {
    final dir = await getApplicationDocumentsDirectory();
    final s = surahNumber.toString().padLeft(3, '0');
    return File('${dir.path}/audio/$reciterId/surah_$s.mp3');
  }

  Future<bool> isSurahDownloaded(String reciterId, int surahNumber) async {
    final f = await _localSurahFile(reciterId, surahNumber);
    return await f.exists() && (await f.length()) > 50000;
  }

  Future<File> downloadSurah({
    required String reciterId,
    required int surahNumber,
    void Function(double progress)? onProgress,
  }) async {
    final target = await _localSurahFile(reciterId, surahNumber);
    await target.parent.create(recursive: true);

    final urls = surahUrls(reciterId, surahNumber);
    Object? lastError;

    for (final url in urls) {
      try {
        final client = http.Client();
        try {
          final req = http.Request('GET', Uri.parse(url));
          final res = await client.send(req).timeout(const Duration(seconds: 30));
          if (res.statusCode != 200) {
            lastError = HttpException('HTTP ${res.statusCode}');
            continue;
          }
          final total = res.contentLength ?? 0;
          int received = 0;
          final tmp = File('${target.path}.part');
          final sink = tmp.openWrite();

          await for (final chunk in res.stream) {
            received += chunk.length;
            sink.add(chunk);
            if (total > 0 && onProgress != null) {
              onProgress((received / total).clamp(0.0, 1.0));
            }
          }
          await sink.flush();
          await sink.close();

          if (await tmp.length() < 50000) {
            await tmp.delete();
            lastError = const FormatException('ملف الصوت غير مكتمل');
            continue;
          }

          if (await target.exists()) await target.delete();
          await tmp.rename(target.path);
          onProgress?.call(1.0);
          return target;
        } finally {
          client.close();
        }
      } catch (e) {
        lastError = e;
      }
    }

    throw Exception('تعذر تنزيل السورة: ${lastError ?? 'خطأ غير معروف'}');
  }

  Future<void> playSurah({
    required String reciterId,
    required int surahNumber,
    double speed = 1.0,
    bool loop = false,
  }) async {
    await player.setSpeed(speed.clamp(0.5, 2.0));
    await player.setLoopMode(loop ? LoopMode.one : LoopMode.off);

    final local = await _localSurahFile(reciterId, surahNumber);
    if (await local.exists() && (await local.length()) > 50000) {
      await player.setAudioSource(AudioSource.file(local.path));
      _startTracking();
      await player.play();
      return;
    }

    final urls = surahUrls(reciterId, surahNumber);
    Object? lastErr;
    for (final url in urls) {
      try {
        await player.setAudioSource(AudioSource.uri(Uri.parse(url)));
        _startTracking();
        await player.play();
        return;
      } catch (e) {
        lastErr = e;
      }
    }
    _stopTracking();
    throw Exception('تعذر تشغيل السورة: ${lastErr ?? 'انقطع الاتصال'}');
  }

  Future<void> playAyah({
    required String reciterId,
    required int surahNumber,
    required int ayahNumber,
    double speed = 1.0,
    int repeatCount = 1,
  }) async {
    await player.setSpeed(speed.clamp(0.5, 2.0));
    final urls = ayahUrls(reciterId, surahNumber, ayahNumber);
    Object? lastErr;

    for (final url in urls) {
      try {
        final single = AudioSource.uri(Uri.parse(url));
        final count = repeatCount.clamp(1, 20);
        if (count == 1) {
          await player.setAudioSource(single);
        } else {
          final children = List.generate(count, (_) => single);
          await player.setAudioSource(ConcatenatingAudioSource(children: children));
        }
        _startTracking();
        await player.play();
        return;
      } catch (e) {
        lastErr = e;
      }
    }
    _stopTracking();
    throw Exception('تعذر تشغيل الآية: ${lastErr ?? 'تعذر الوصول للملف'}');
  }

  void _startTracking() {
    _listenAccumulator?.cancel();
    _listenAccumulator = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (player.playing) {
        _pendingSeconds += 5;
        if (_pendingSeconds >= 15) {
          final toSave = _pendingSeconds;
          _pendingSeconds = 0;
          await StorageService.addListeningSeconds(toSave);
        }
      }
    });
  }

  void _stopTracking() {
    _listenAccumulator?.cancel();
    _listenAccumulator = null;
    if (_pendingSeconds > 0) {
      final toSave = _pendingSeconds;
      _pendingSeconds = 0;
      unawaited(StorageService.addListeningSeconds(toSave));
    }
  }

  Future<void> pause() async {
    await player.pause();
    _stopTracking();
  }

  Future<void> stop() async {
    await player.stop();
    _stopTracking();
  }
}
