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
  bool _loading = true, _submitted = false;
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
    final qs = first != null
        ? await QuizGenerator.generateQuiz(count: 5, surah: first.number, type: 'completion')
        : <QuizQuestion>[];
    if (!mounted) return;
    setState(() { _surahs = surahs; _selectedSurah = first; _questions = qs; _loading = false; });
  }

  Future<void> _selectSurah(Surah s) async {
    final qs = await QuizGenerator.generateQuiz(count: 5, surah: s.number, type: 'completion');
    if (!mounted) return;
    setState(() { _selectedSurah = s; _questions = qs; _answers.clear(); _submitted = false; _score = 0; });
  }

  Future<void> _submit() async {
    int correct = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctIndex) correct++;
    }
    final pct = _questions.isEmpty ? 0 : ((correct / _questions.length) * 100).round();
    setState(() { _submitted = true; _score = pct; });
    await StorageService.setLastQuizScore(pct);
    if (correct > 0) await StorageService.addPoints(correct * 10);
    await StorageService.recordTodayActivity(quizDelta: correct);
    if (mounted) setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Column(
        children: [
          IslamicCurvedHeader(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              child: Row(
                children: [
                  if (Navigator.of(context).canPop())
                    IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.lightGold), onPressed: () => Navigator.of(context).maybePop()),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('اختبارات الحفظ', style: TextStyle(color: AppTheme.lightGold, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('آخر نتيجة: ${StorageService.lastQuizScore}% • النقاط: ${StorageService.points}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
                : ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12), decoration: AppTheme.ornateFrame(isDark: isDark),
                        child: DropdownButtonFormField<int>(
                          initialValue: _selectedSurah?.number, isExpanded: true,
                          decoration: InputDecoration(labelText: 'اختر السورة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                          items: _surahs.map((s) => DropdownMenuItem(value: s.number, child: Text('${s.number}. ${s.name}'))).toList(),
                          onChanged: (n) { if (n != null) _selectSurah(_surahs.firstWhere((item) => item.number == n)); },
                        ),
                      ),
                      if (_submitted) ...[
                        const SizedBox(height: 12),
                        Container(padding: const EdgeInsets.all(16), decoration: AppTheme.emeraldCardDecoration(), child: Text('نتيجتك: $_score%', textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.lightGold, fontSize: 22, fontWeight: FontWeight.bold))),
                      ],
                      const SizedBox(height: 12),
                      ...List.generate(_questions.length, (qi) {
                        final q = _questions[qi];
                        final chosen = _answers[qi];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14), decoration: AppTheme.ornateFrame(isDark: isDark),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('${qi + 1}. ${q.prompt}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              const GoldOrnamentDivider(),
                              ...List.generate(q.options.length, (oi) {
                                final isOk = _submitted && oi == q.correctIndex;
                                final isWrong = _submitted && chosen == oi && oi != q.correctIndex;
                                return RadioListTile<int>(
                                  value: oi, groupValue: chosen, activeColor: AppTheme.gold, title: Text(q.options[oi]),
                                  subtitle: isOk ? const Text('صحيح', style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)) : (isWrong ? const Text('اختيارك', style: TextStyle(color: Colors.redAccent)) : null),
                                  onChanged: _submitted ? null : (v) { if (v != null) setState(() => _answers[qi] = v); },
                                );
                              }),
                            ],
                          ),
                        );
                      }),
                      if (_questions.isNotEmpty)
                        ElevatedButton.icon(
                          onPressed: _submitted ? () { if (_selectedSurah != null) _selectSurah(_selectedSurah!); } : _submit,
                          icon: Icon(_submitted ? Icons.refresh : Icons.check_circle),
                          label: Text(_submitted ? 'إعادة الاختبار' : 'إرسال الإجابات'),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
