import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer player = AudioPlayer();

  String buildSurahAudioUrl(String reciterCode, int surahNumber) {
    return 'https://cdn.islamic.network/quran/audio-surah/128/$reciterCode/$surahNumber.mp3';
  }

  Future<File> getLocalSurahFile(String reciterCode, int surahNumber) async {
    final dir = await getApplicationDocumentsDirectory();
    final safeCode = reciterCode.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final folder = Directory('${dir.path}/hifzi_audio/$safeCode');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return File('${folder.path}/$surahNumber.mp3');
  }

  Future<bool> isSurahDownloaded(String reciterCode, int surahNumber) async {
    final file = await getLocalSurahFile(reciterCode, surahNumber);
    if (!await file.exists()) return false;
    final len = await file.length();
    return len > 2048;
  }

  Future<void> downloadSurah(String reciterCode, int surahNumber) async {
    final url = buildSurahAudioUrl(reciterCode, surahNumber);
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200 || response.bodyBytes.length < 2048) {
      throw Exception('تعذر تنزيل الصوت (HTTP ${response.statusCode})');
    }
    final file = await getLocalSurahFile(reciterCode, surahNumber);
    await file.writeAsBytes(response.bodyBytes, flush: true);
  }

  Future<void> playSurah({
    required String reciterCode,
    required int surahNumber,
    double speed = 1.0,
    bool loopSurah = false,
  }) async {
    await player.setSpeed(speed);
    await player.setLoopMode(loopSurah ? LoopMode.one : LoopMode.off);

    final localFile = await getLocalSurahFile(reciterCode, surahNumber);
    if (await localFile.exists() && await localFile.length() > 2048) {
      await player.setFilePath(localFile.path);
    } else {
      final url = buildSurahAudioUrl(reciterCode, surahNumber);
      await player.setUrl(url);
    }
    await player.play();
  }
}
