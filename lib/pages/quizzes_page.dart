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
  Surah? _selectedSurah;
  List<QuizQuestion> _questions = [];
  final Map<int, int> _answers = {};
  bool _loading = true;
  bool _submitted = false;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final surahs = await QuranService.loadQuran();
    if (!mounted) return;
    final first = surahs.isNotEmpty ? surahs.first : null;
    final questions = first != null
        ? await QuizGenerator.generateQuiz(
            count: 5,
            surah: first.number,
            type: 'completion',
          )
        : <QuizQuestion>[];
    if (!mounted) return;
    setState(() {
      _surahs = surahs;
      _selectedSurah = first;
      _questions = questions;
      _loading = false;
    });
  }

  Future<void> _selectSurah(Surah surah) async {
    final questions = await QuizGenerator.generateQuiz(
      count: 5,
      surah: surah.number,
      type: 'completion',
    );
    if (!mounted) return;
    setState(() {
      _selectedSurah = surah;
      _questions = questions;
      _answers.clear();
      _submitted = false;
      _score = 0;
    });
  }

  Future<void> _submitQuiz() async {
    int correct = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctIndex) {
        correct++;
      }
    }
    final percentage = _questions.isEmpty
        ? 0
        : ((correct / _questions.length) * 100).round();

    setState(() {
      _submitted = true;
      _score = percentage;
    });

    await StorageService.setLastQuizScore(int.parse(percentage.toString()));
    if (correct > 0) {
      await StorageService.addPoints(correct * 10);
    }
    await StorageService.recordTodayActivity(quizDelta: correct);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('اختبارات الحفظ')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: DropdownButtonFormField<int>(
                    initialValue: _selectedSurah?.number,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'اختر السورة',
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
                      final s = _surahs.firstWhere((item) => item.number == num);
                      _selectSurah(s);
                    },
                  ),
                ),
                const SizedBox(height: 14),
                if (_submitted)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.ornateFrame(isDark: isDark),
                    child: Text(
                      'نتيجة الاختبار: $_score%',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.gold,
                      ),
                    ),
                  ),
                ...List.generate(_questions.length, (qIndex) {
                  final q = _questions[qIndex];
                  final chosen = _answers[qIndex];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.ornateFrame(isDark: isDark),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '${qIndex + 1}. ${q.prompt}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...List.generate(q.options.length, (optIndex) {
                          final isSelected = chosen == optIndex;
                          return RadioListTile<int>(
                            value: optIndex,
                            groupValue: chosen,
                            activeColor: AppTheme.gold,
                            title: Text(q.options[optIndex]),
                            subtitle: _submitted && optIndex == q.correctIndex
                                ? const Text(
                                    'الإجابة الصحيحة',
                                    style: TextStyle(color: AppTheme.gold),
                                  )
                                : (isSelected && _submitted
                                    ? const Text(
                                        'اختيارك',
                                        style: TextStyle(color: Colors.redAccent),
                                      )
                                    : null),
                            onChanged: _submitted
                                ? null
                                : (val) {
                                    if (val == null) return;
                                    setState(() => _answers[qIndex] = val);
                                  },
                          );
                        }),
                      ],
                    ),
                  );
                }),
                if (_questions.isNotEmpty)
                  ElevatedButton.icon(
                    onPressed: _submitted
                        ? () {
                            if (_selectedSurah != null) {
                              _selectSurah(_selectedSurah!);
                            }
                          }
                        : _submitQuiz,
                    icon: Icon(_submitted ? Icons.refresh : Icons.check_circle),
                    label: Text(_submitted ? 'إعادة الاختبار' : 'إرسال الإجابات'),
                  ),
              ],
            ),
    );
  }
}
