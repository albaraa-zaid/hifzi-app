import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

class QuranService {
  final AudioPlayer _audioPlayer = AudioPlayer();

  // قائمة القراء المعتمدين بروابط EveryAyah المستقرة
  static const Map<String, String> reciters = {
    'مشاري العفاسي': 'Alafasy_128kbps',
    'عبد الباسط عبد الصمد': 'Abdul_Basit_Murattal_192kbps',
    'ماهر المعيقلي': 'MaherAlMuaiqly128kbps',
    'سعد الغامدي': 'Ghamadi_40kbps',
    'محمود خليل الحصري': 'Husary_128kbps',
  };

  AudioPlayer get player => _audioPlayer;

  // توليد رابط الصوت الصحيح لأي آية
  String getAyahAudioUrl(int surahNumber, int ayahNumber, String reciterFolder) {
    final surahStr = surahNumber.toString().padLeft(3, '0');
    final ayahStr = ayahNumber.toString().padLeft(3, '0');
    return 'https://everyayah.com';
  }

  // تشغيل آية محددة مع دعم التكرار والسرعة
  Future<void> playAyah({
    required int surahNumber,
    required int ayahNumber,
    String reciterFolder = 'Alafasy_128kbps',
    int repeatCount = 1,
    double speed = 1.0,
  }) async {
    try {
      final url = getAyahAudioUrl(surahNumber, ayahNumber, reciterFolder);
      await _audioPlayer.stop();
      await _audioPlayer.setSpeed(speed);
      await _audioPlayer.setUrl(url);

      for (int i = 0; i < repeatCount; i++) {
        await _audioPlayer.seek(Duration.zero);
        await _audioPlayer.play();
        await _audioPlayer.playerStateStream.firstWhere(
          (state) => state.processingState == ProcessingState.completed,
        );
        if (i < repeatCount - 1) {
          await Future.delayed(const Duration(seconds: 1));
        }
      }
    } catch (e) {
      throw Exception('تعذر تشغيل التلاوة، تأكد من الاتصال بالإنترنت: $e');
    }
  }

  // جلب التفسير الميسر الحقيقي لأي آية
  Future<String> getAyahTafsir(int surahNumber, int ayahNumber) async {
    try {
      final url = Uri.parse(
          'https://alquran.cloud');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data']['text'] ?? 'لم يتم العثور على التفسير.';
      } else {
        return 'تعذر تحميل التفسير حالياً.';
      }
    } catch (e) {
      return 'لا يوجد اتصال بالإنترنت لعرض التفسير.';
    }
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
