import 'dart:math';
import '../models/surah_model.dart';

class QuizQuestion {
  final String type; // complete_ayah | verse_order | hide_ayah
  final String prompt;
  final String versePreview;
  final List<String> options;
  final int correctIndex;

  const QuizQuestion({
    required this.type,
    required this.prompt,
    required this.versePreview,
    required this.options,
    required this.correctIndex,
  });
}

class QuizGenerator {
  static List<QuizQuestion> generateForSurah({
    required Surah surah,
    required String type,
    required int count,
  }) {
    final ayahs = surah.ayahs;
    if (ayahs.isEmpty) return const [];

    final random = Random();
    final targetCount = min(count, ayahs.length);
    final questions = <QuizQuestion>[];

    final indices = List<int>.generate(ayahs.length, (i) => i)..shuffle(random);

    for (int i = 0; i < targetCount; i++) {
      final idx = indices[i];
      final ayah = ayahs[idx];
      final nextAyah = (idx + 1 < ayahs.length) ? ayahs[idx + 1] : null;

      // تجميع خيارات من نفس السورة فقط
      final pool = <String>[];
      for (final candidate in ayahs) {
        if (candidate.number != ayah.number) {
          pool.add(candidate.text);
        }
      }
      pool.shuffle(random);

      if (type == 'verse_order' && nextAyah != null) {
        final distractors = <String>[];
        for (final candidate in ayahs) {
          if (candidate.number != nextAyah.number &&
              candidate.number != ayah.number) {
            distractors.add(candidate.text);
          }
          if (distractors.length == 3) break;
        }
        while (distractors.length < 3 && pool.isNotEmpty) {
          final item = pool.removeAt(0);
          if (item != nextAyah.text && !distractors.contains(item)) {
            distractors.add(item);
          }
        }

        final options = <String>[nextAyah.text, ...distractors]..shuffle(random);
        final correctIndex = options.indexOf(nextAyah.text);

        questions.add(
          QuizQuestion(
            type: 'verse_order',
            prompt: 'ما الآية التي تلي الآية ${ayah.number} مباشرة؟',
            versePreview: '${ayah.text} ﴿${ayah.number}﴾',
            options: options,
            correctIndex: correctIndex,
          ),
        );
      } else if (type == 'hide_ayah') {
        final distractors = pool.take(3).toList();
        final options = <String>[ayah.text, ...distractors]..shuffle(random);
        final correctIndex = options.indexOf(ayah.text);

        questions.add(
          QuizQuestion(
            type: 'hide_ayah',
            prompt: 'اختر نص الآية رقم ${ayah.number} الصحيحة:',
            versePreview: '${ayah.text} ﴿${ayah.number}﴾',
            options: options,
            correctIndex: correctIndex,
          ),
        );
      } else {
        // complete_ayah
        final words = ayah.text.split(RegExp(r'\s+'));
        final splitAt = words.length > 3 ? (words.length ~/ 2) : 1;
        final prefix = words.take(splitAt).join(' ');
        final suffix = words.skip(splitAt).join(' ');

        final suffixPool = <String>[];
        for (final candidate in ayahs) {
          if (candidate.number == ayah.number) continue;
          final cWords = candidate.text.split(RegExp(r'\s+'));
          final cSplit = cWords.length > 3 ? (cWords.length ~/ 2) : 1;
          final cSuffix = cWords.skip(cSplit).join(' ');
          if (cSuffix.isNotEmpty && cSuffix != suffix) {
            suffixPool.add(cSuffix);
          }
        }
        suffixPool.shuffle(random);

        final distractors = suffixPool.take(3).toList();
        while (distractors.length < 3) {
          distractors.add('... (من آيات السورة)');
        }

        final options = <String>[suffix, ...distractors]..shuffle(random);
        final correctIndex = options.indexOf(suffix);

        questions.add(
          QuizQuestion(
            type: 'complete_ayah',
            prompt: 'أكمل الآية رقم ${ayah.number}:',
            versePreview: '$prefix ... ﴿${ayah.number}﴾',
            options: options,
            correctIndex: correctIndex,
          ),
        );
      }
    }

    return questions;
  }
}
