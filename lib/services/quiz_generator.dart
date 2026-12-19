import 'dart:math';
import '../models/surah_model.dart';
import 'quran_service.dart';

class QuizQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;

  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });
}

class QuizGenerator {
  static final Random _random = Random();

  static List<QuizQuestion> generateForSurah(
    Surah surah, {
    int count = 5,
    String type = 'completion',
  }) {
    final ayahs = surah.ayahs;
    if (ayahs.isEmpty) return const [];

    final questions = <QuizQuestion>[];
    final targetCount = min(count, ayahs.length);

    for (int i = 0; i < targetCount; i++) {
      final ayah = ayahs[i];
      final correctText = ayah.text.trim();

      final distractors = <String>[];
      for (final other in ayahs) {
        if (other.number != ayah.number && distractors.length < 3) {
          distractors.add(other.text.trim());
        }
      }

      while (distractors.length < 3) {
        distractors.add('آية أخرى من سورة ${surah.name}');
      }

      final options = <String>[correctText, ...distractors.take(3)];
      options.shuffle(_random);
      final correctIndex = options.indexOf(correctText);

      final prompt = type == 'verse_number'
          ? 'ما نص الآية رقم ${ayah.number} من سورة ${surah.name}؟'
          : 'أكمل / اختر نص الآية ${ayah.number} من سورة ${surah.name}:';

      questions.add(
        QuizQuestion(
          prompt: prompt,
          options: options,
          correctIndex: correctIndex,
        ),
      );
    }

    return questions;
  }

  static Future<List<QuizQuestion>> generateQuiz({
    required int count,
    required int surah,
    required String type,
  }) async {
    final surahs = await QuranService.loadQuran();
    if (surahs.isEmpty) return const [];

    final targetSurah = surahs.firstWhere(
      (s) => s.number == surah,
      orElse: () => surahs.first,
    );

    return generateForSurah(
      targetSurah,
      count: count,
      type: type,
    );
  }
}
