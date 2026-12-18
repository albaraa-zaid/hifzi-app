import 'dart:math';
import '../models/quiz_model.dart';
import '../models/surah_model.dart';
import 'storage_service.dart';

class QuizGenerator {
  static final Random _random = Random();

  static List<QuizQuestion> generate(QuizType type, List<Surah> allSurahs) {
    final openedIds = StorageService.openedSurahs.toSet();
    final unlockedSurahs = allSurahs
        .where((s) => openedIds.contains('${s.number}') && s.ayahs.isNotEmpty)
        .toList();

    if (unlockedSurahs.isEmpty) {
      return const <QuizQuestion>[];
    }

    final targetCount = switch (type) {
      QuizType.completeAyah => 10,
      QuizType.orderAyahs => 8,
      QuizType.listening => 7,
      QuizType.chooseSurah => 10,
      QuizType.hideAyah => 8,
    };

    final questions = <QuizQuestion>[];

    for (int i = 0; i < targetCount; i++) {
      final surah = unlockedSurahs[_random.nextInt(unlockedSurahs.length)];
      final ayahs = surah.ayahs;

      switch (type) {
        case QuizType.completeAyah:
          final idx = ayahs.length > 1 ? _random.nextInt(ayahs.length - 1) : 0;
          final current = ayahs[idx];
          final next = ayahs.length > 1 ? ayahs[idx + 1] : current;
          final distractors = _pickDistractorTexts(allSurahs, next.text, 3);
          final options = <String>[next.text, ...distractors]..shuffle(_random);
          questions.add(
            QuizQuestion(
              type: type,
              surahNumber: surah.number,
              surahName: surah.name,
              prompt: 'أكمل بعد قوله تعالى:\n«${current.text}»',
              options: options,
              correctIndex: options.indexOf(next.text),
              orderedParts: const <String>[],
              hiddenOrFullAyah: next.text,
            ),
          );

        case QuizType.orderAyahs:
          final sliceLen = min(3, ayahs.length);
          final startIdx = ayahs.length > sliceLen
              ? _random.nextInt(ayahs.length - sliceLen + 1)
              : 0;
          final ordered = ayahs
              .skip(startIdx)
              .take(sliceLen)
              .map((a) => '﴿${a.number}﴾ ${a.text}')
              .toList();
          questions.add(
            QuizQuestion(
              type: type,
              surahNumber: surah.number,
              surahName: surah.name,
              prompt: 'رتّب الآيات التالية من سورة ${surah.name} بالسحب والإفلات:',
              options: const <String>[],
              correctIndex: 0,
              orderedParts: ordered,
              hiddenOrFullAyah: ordered.join('\n'),
            ),
          );

        case QuizType.listening:
          final distractors = _pickDistractorSurahs(allSurahs, surah.name, 3);
          final options = <String>[surah.name, ...distractors]..shuffle(_random);
          questions.add(
            QuizQuestion(
              type: type,
              surahNumber: surah.number,
              surahName: surah.name,
              prompt: 'استمع إلى التلاوة ثم اختر اسم السورة الصحيحة:',
              options: options,
              correctIndex: options.indexOf(surah.name),
              orderedParts: const <String>[],
              hiddenOrFullAyah: surah.name,
            ),
          );

        case QuizType.chooseSurah:
          final ayah = ayahs[_random.nextInt(ayahs.length)];
          final distractors = _pickDistractorSurahs(allSurahs, surah.name, 3);
          final options = <String>[surah.name, ...distractors]..shuffle(_random);
          questions.add(
            QuizQuestion(
              type: type,
              surahNumber: surah.number,
              surahName: surah.name,
              prompt: 'في أي سورة وردت هذه الآية؟\n«${ayah.text}»',
              options: options,
              correctIndex: options.indexOf(surah.name),
              orderedParts: const <String>[],
              hiddenOrFullAyah: '${surah.name} — الآية ${ayah.number}',
            ),
          );

        case QuizType.hideAyah:
          final ayah = ayahs[_random.nextInt(ayahs.length)];
          final options = <String>[
            'سمّعت الآية من ذاكرتي بشكل صحيح',
            'أحتاج لمراجعة الآية مرة أخرى',
          ];
          questions.add(
            QuizQuestion(
              type: type,
              surahNumber: surah.number,
              surahName: surah.name,
              prompt:
                  'الآية مخفية للاختبار: سورة ${surah.name} — الآية رقم ${ayah.number}.\nسمّعها غيباً ثم اختر حالتك:',
              options: options,
              correctIndex: 0,
              orderedParts: const <String>[],
              hiddenOrFullAyah: '﴿${ayah.number}﴾ ${ayah.text}',
            ),
          );
      }
    }

    return questions;
  }

  static List<String> _pickDistractorTexts(
    List<Surah> allSurahs,
    String exclude,
    int count,
  ) {
    final pool = <String>[];
    for (final s in allSurahs) {
      for (final a in s.ayahs) {
        if (a.text != exclude) pool.add(a.text);
      }
      if (pool.length >= 80) break;
    }
    pool.shuffle(_random);
    return pool.take(count).toList();
  }

  static List<String> _pickDistractorSurahs(
    List<Surah> allSurahs,
    String excludeName,
    int count,
  ) {
    final names = allSurahs
        .map((s) => s.name)
        .where((name) => name != excludeName)
        .toList()
      ..shuffle(_random);
    return names.take(count).toList();
  }
}
