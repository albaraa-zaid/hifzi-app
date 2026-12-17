enum QuizType {
  completeAyah,   // 1. أكمل الآية (10 أسئلة)
  orderAyahs,     // 2. ترتيب الآيات (8 أسئلة)
  listening,      // 3. اختبار الاستماع (7 أسئلة)
  chooseSurah,    // 4. اختر السورة (10 أسئلة)
  hideAyah,       // 5. أخفِ الآية (8 أسئلة)
}

class QuizQuestion {
  final QuizType type;
  final int surahNumber;
  final String surahName;
  final String prompt;
  final String? hiddenOrFullAyah;
  final List<String> options;
  final int correctIndex;
  final List<String> orderedParts;

  QuizQuestion({
    required this.type,
    required this.surahNumber,
    required this.surahName,
    required this.prompt,
    this.hiddenOrFullAyah,
    this.options = const [],
    this.correctIndex = 0,
    this.orderedParts = const [],
  });
}
