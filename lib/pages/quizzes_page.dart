import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/quran_service.dart';
import '../services/quiz_generator.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class QuizzesPage extends StatefulWidget {
  const QuizzesPage({super.key});

  @override
  State<QuizzesPage> createState() => _QuizzesPageState();
}

class _QuizzesPageState extends State<QuizzesPage> {
  List<Surah> _surahs = [];
  bool _loading = true;

  Surah? _selectedSurah;
  String _quizType = 'complete_ayah'; // complete_ayah | verse_order | hide_ayah
  int _questionCount = 5;

  List<QuizQuestion> _questions = [];
  int _currentIndex = 0;
  int? _selectedOption;
  bool _answered = false;
  int _correctCount = 0;
  bool _finished = false;
  bool _revealHiddenVerse = false;

  @override
  void initState() {
    super.initState();
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    final surahs = await QuranService.loadQuran();
    if (!mounted) return;
    setState(() {
      _surahs = surahs;
      _loading = false;
      _selectedSurah = surahs.isNotEmpty ? surahs.first : null;
    });
    if (_selectedSurah != null) {
      _generateQuiz();
    }
  }

  void _generateQuiz() {
    final surah = _selectedSurah;
    if (surah == null) return;
    final qs = QuizGenerator.generateForSurah(
      surah: surah,
      type: _quizType,
      count: _questionCount,
    );
    setState(() {
      _questions = qs;
      _currentIndex = 0;
      _selectedOption = null;
      _answered = false;
      _correctCount = 0;
      _finished = false;
      _revealHiddenVerse = false;
    });
  }

  Future<void> _submitAnswer(int optionIndex) async {
    if (_answered || _questions.isEmpty) return;
    final q = _questions[_currentIndex];
    final isCorrect = optionIndex == q.correctIndex;

    setState(() {
      _selectedOption = optionIndex;
      _answered = true;
      _revealHiddenVerse = true;
      if (isCorrect) _correctCount++;
    });

    if (isCorrect) {
      await StorageService.setPoints(StorageService.points + 10);
    }
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _answered = false;
        _revealHiddenVerse = false;
      });
      return;
    }

    final scoreText = '$_correctCount/${_questions.length}';
    await StorageService.setLastQuizScore(scoreText);
    await StorageService.recordTodayActivity(quizDelta: 1);
    if (!mounted) return;
    setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('اختبارات الحفظ')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : _surahs.isEmpty
              ? const Center(child: Text('تعذر تحميل السور للاختبار.'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // إعدادات الاختبار: السورة + النوع + العدد
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: AppTheme.ornateFrame(isDark: isDark),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'إعداد الاختبار (خيارات من نفس السورة)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            value: _selectedSurah?.number,
                            decoration: InputDecoration(
                              labelText: 'السورة',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: _surahs
                                .map(
                                  (s) => DropdownMenuItem<int>(
                                    value: s.number,
                                    child: Text('${s.number}. ${s.name}'),
                                  ),
                                )
                                .toList(),
                            onChanged: (num) {
                              if (num == null) return;
                              final s =
                                  _surahs.firstWhere((item) => item.number == num);
                              setState(() => _selectedSurah = s);
                              _generateQuiz();
                            },
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ChoiceChip(
                                label: const Text('أكمل الآية'),
                                selected: _quizType == 'complete_ayah',
                                selectedColor: AppTheme.gold,
                                onSelected: (_) {
                                  setState(() => _quizType = 'complete_ayah');
                                  _generateQuiz();
                                },
                              ),
                              ChoiceChip(
                                label: const Text('ترتيب الآيات'),
                                selected: _quizType == 'verse_order',
                                selectedColor: AppTheme.gold,
                                onSelected: (_) {
                                  setState(() => _quizType = 'verse_order');
                                  _generateQuiz();
                                },
                              ),
                              ChoiceChip(
                                label: const Text('أخفِ الآية'),
                                selected: _quizType == 'hide_ayah',
                                selectedColor: AppTheme.gold,
                                onSelected: (_) {
                                  setState(() => _quizType = 'hide_ayah');
                                  _generateQuiz();
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Text(
                                'عدد الأسئلة: ',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 8),
                              for (final n in [5, 10]) ...[
                                ChoiceChip(
                                  label: Text('$n'),
                                  selected: _questionCount == n,
                                  selectedColor: AppTheme.gold,
                                  onSelected: (_) {
                                    setState(() => _questionCount = n);
                                    _generateQuiz();
                                  },
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (_finished)
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: AppTheme.ornateFrame(isDark: isDark),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.emoji_events_rounded,
                              size: 54,
                              color: AppTheme.gold,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'اكتمل الاختبار!',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'نتيجتك: $_correctCount من ${_questions.length}',
                              style: const TextStyle(
                                fontSize: 18,
                                color: AppTheme.gold,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _generateQuiz,
                              icon: const Icon(Icons.refresh),
                              label: const Text('إعادة الاختبار'),
                            ),
                          ],
                        ),
                      )
                    else if (_questions.isEmpty)
                      const Center(child: Text('لا توجد أسئلة متاحة.'))
                    else
                      _buildQuestionCard(
                        context,
                        isDark: isDark,
                        question: _questions[_currentIndex],
                      ),
                  ],
                ),
    );
  }

  Widget _buildQuestionCard(
    BuildContext context, {
    required bool isDark,
    required QuizQuestion question,
  }) {
    final hideFullVerse =
        question.type == 'hide_ayah' && !_answered && !_revealHiddenVerse;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.ornateFrame(isDark: isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'سؤال ${_currentIndex + 1} من ${_questions.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.gold,
                ),
              ),
              Text(
                'النقاط: ${StorageService.points}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            question.prompt,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.gold.withValues(alpha: 0.6)),
            ),
            child: Text(
              hideFullVerse
                  ? '••••• الآية مخفية بالكامل — اختر الإجابة الصحيحة •••••'
                  : question.versePreview,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                height: 1.85,
              ),
            ),
          ),
          const SizedBox(height: 14),

          ...List.generate(question.options.length, (i) {
            final opt = question.options[i];
            Color? bgColor;
            Color borderColor = AppTheme.gold.withValues(alpha: 0.5);

            if (_answered) {
              if (i == question.correctIndex) {
                bgColor = Colors.green.withValues(alpha: 0.22);
                borderColor = Colors.green;
              } else if (i == _selectedOption) {
                bgColor = Colors.red.withValues(alpha: 0.22);
                borderColor = Colors.red;
              }
            } else if (_selectedOption == i) {
              bgColor = AppTheme.gold.withValues(alpha: 0.2);
              borderColor = AppTheme.gold;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _answered ? null : () => _submitAnswer(i),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: borderColor, width: 1.5),
                  ),
                  child: Text(
                    opt,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 16, height: 1.6),
                  ),
                ),
              ),
            );
          }),

          if (_answered) ...[
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _nextQuestion,
              icon: Icon(
                _currentIndex + 1 < _questions.length
                    ? Icons.arrow_back_rounded
                    : Icons.check_circle_rounded,
              ),
              label: Text(
                _currentIndex + 1 < _questions.length
                    ? 'التالي'
                    : 'عرض النتيجة',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
