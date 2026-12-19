import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer player = AudioPlayer();

  // خريطة ربط أكواد القراء بخوادم MP3Quran السريعة والمستقرة للسور الكاملة
  static const Map<String, String> _mp3QuranServers = {
    'ar.alafasy': 'https://mp3quran.net',
    'ar.abdulbasitmurattal': 'https://mp3quran.net',
    'ar.abdulbasitmujawwad': 'https://mp3quran.net',
    'ar.husary': 'https://mp3quran.net',
    'ar.husarymujawwad': 'https://mp3quran.net',
    'ar.minshawi': 'https://mp3quran.net',
    'ar.minshawimujawwad': 'https://mp3quran.net',
    'ar.mahermuaiqly': 'https://mp3quran.net',
    'ar.sudais': 'https://mp3quran.net',
    'ar.shuraym': 'https://mp3quran.net',
    'ar.ghamadi': 'https://mp3quran.net',
    'ar.ajamy': 'https://mp3quran.net',
    'ar.hudhaify': 'https://mp3quran.net',
    'ar.muhammadayyoub': 'https://mp3quran.net',
    'ar.muhammadjibreel': 'https://mp3quran.net',
    'ar.hani': 'https://mp3quran.net',
    'ar.fares': 'https://mp3quran.net',
    'ar.dosari': 'https://mp3quran.net',
    'ar.qatami': 'https://mp3quran.net',
    'ar.basfar': 'https://mp3quran.net',
    'ar.juhanee': 'https://mp3quran.net',
    'ar.shaatree': 'https://mp3quran.net',
    'ar.rifai': 'https://mp3quran.net',
    'ar.tablaway': 'https://mp3quran.net',
    'ar.akhdar': 'https://mp3quran.net',
    'ar.ayman': 'https://mp3quran.net',
    'ar.khalefa': 'https://mp3quran.net',
    'ar.salahbudair': 'https://mp3quran.net',
    'ar.abdullahbasfar': 'https://mp3quran.net',
    'ar.warsh': 'https://mp3quran.net',
  };

  // خريطة ربط أكواد القراء بخوادم EveryAyah لتلاوة الآيات المنفردة والتكرار
  static const Map<String, String> _everyAyahFolders = {
    'ar.alafasy': 'Alafasy_128kbps',
    'ar.abdulbasitmurattal': 'Abdul_Basit_Murattal_192kbps',
    'ar.abdulbasitmujawwad': 'Abdul_Basit_Mujawwad_128kbps',
    'ar.husary': 'Husary_128kbps',
    'ar.husarymujawwad': 'Husary_Mujawwad_128kbps',
    'ar.minshawi': 'Minshawy_Murattal_128kbps',
    'ar.minshawimujawwad': 'Minshawy_Mujawwad_192kbps',
    'ar.mahermuaiqly': 'MaherAlMuaiqly128kbps',
    'ar.sudais': 'Abdurrahmaan_As-Sudais_192kbps',
    'ar.shuraym': 'Saood_ash-Shuraym_128kbps',
    'ar.ghamadi': 'Ghamadi_40kbps',
    'ar.ajamy': 'Ahmed_ibn_Ali_al-Ajamy_128kbps_ketaballah.net',
    'ar.hudhaify': 'Hudhaify_128kbps',
    'ar.muhammadayyoub': 'Muhammad_Ayyoub_128kbps',
    'ar.muhammadjibreel': 'Muhammad_Jibreel_128kbps',
    'ar.hani': 'Hani_Rifai_192kbps',
    'ar.fares': 'Fares_Abbad_64kbps',
    'ar.dosari': 'Yasser_Ad-Dussary_128kbps',
    'ar.qatami': 'Nasser_Alqatami_128kbps',
    'ar.basfar': 'Abdullah_Basfar_192kbps',
    'ar.juhanee': 'Abdullaah_3awwaad_Al-Juhaynee_128kbps',
    'ar.shaatree': 'Abu_Bakr_Ash-Shaatree_128kbps',
    'ar.tablaway': 'Mohammad_al_Tablaway_128kbps',
    'ar.akhdar': 'Ibrahim_Akhdar_32kbps',
    'ar.ayman': 'Ayman_Sowaid_64kbps',
    'ar.khalefa': 'khalefa_al_tunaiji_64kbps',
    'ar.salahbudair': 'Salah_Al_Budair_128kbps',
  };

  // رابط السورة الكاملة من MP3Quran (رقم السورة 3 خانات مثل 001.mp3)
  String buildSurahAudioUrl(String reciterCode, int surahNumber) {
    final server = _mp3QuranServers[reciterCode] ?? 'https://mp3quran.net';
    final surahStr = surahNumber.toString().padLeft(3, '0');
    return '$server/$surahStr.mp3';
  }

  // رابط الآية المنفردة من EveryAyah (مثال: 001001.mp3)
  String buildAyahAudioUrl(String reciterCode, int surahNumber, int ayahNumber) {
    final folder = _everyAyahFolders[reciterCode] ?? 'Alafasy_128kbps';
    final surahStr = surahNumber.toString().padLeft(3, '0');
    final ayahStr = ayahNumber.toString().padLeft(3, '0');
    return 'https://everyayah.com';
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

  // تشغيل سورة كاملة (من الملف المحلي إن وجد أو من الإنترنت)
  Future<void> playSurah({
    required String reciterCode,
    required int surahNumber,
    double speed = 1.0,
    bool loopSurah = false,
  }) async {
    await player.stop();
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

  // تشغيل آية محددة مع ميزة التكرار الذكي للحفظ
  Future<void> playAyahWithRepeat({
    required String reciterCode,
    required int surahNumber,
    required int ayahNumber,
    int repeatCount = 1,
    double speed = 1.0,
  }) async {
    final url = buildAyahAudioUrl(reciterCode, surahNumber, ayahNumber);
    await player.stop();
    await player.setLoopMode(LoopMode.off);
    await player.setSpeed(speed);
    await player.setUrl(url);

    for (int i = 0; i < repeatCount; i++) {
      await player.seek(Duration.zero);
      await player.play();
      await player.playerStateStream.firstWhere(
        (state) => state.processingState == ProcessingState.completed,
      );
      if (i < repeatCount - 1) {
        await Future.delayed(const Duration(seconds: 1));
      }
    }
  }
}
