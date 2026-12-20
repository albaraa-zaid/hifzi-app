import 'dart:math';
import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class _QuizQuestion {
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String prompt;
  final String correctAnswer;
  final List<String> options;

  const _QuizQuestion({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.prompt,
    required this.correctAnswer,
    required this.options,
  });
}

class QuizAndRecitationPage extends StatefulWidget {
  final List<Surah> surahs;
  final int initialTab; // 0 = اختبارات، 1 = تسميع صوتي
  final String reciterId;
  final bool isDark;
  final VoidCallback onProgressChanged;

  const QuizAndRecitationPage({
    super.key,
    required this.surahs,
    this.initialTab = 0,
    required this.reciterId,
    required this.isDark,
    required this.onProgressChanged,
  });

  @override
  State<QuizAndRecitationPage> createState() => _QuizAndRecitationPageState();
}

class _QuizAndRecitationPageState extends State<QuizAndRecitationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  // حالة الاختبار
  int _quizSurah = 1;
  List<_QuizQuestion> _questions = const [];
  int _qIndex = 0;
  String? _selectedOption;
  bool? _isCorrect;
  int _correctCount = 0;
  int _earnedPoints = 0;
  bool _finished = false;

  // حالة التسميع الصوتي
  int _reciteSurah = 2;
  int _fromAyah = 1;
  int _toAyah = 5;
  bool _isPlayingRef = false;
  String? _reciteStatus;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
    _generateQuiz();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Surah get _currentQuizSurah {
    return widget.surahs.firstWhere(
      (s) => s.number == _quizSurah,
      orElse: () => widget.surahs.first,
    );
  }

  void _generateQuiz() {
    final surah = _currentQuizSurah;
    final rng = Random(DateTime.now().millisecondsSinceEpoch);
    final ayahs = surah.ayahs;
    final list = <_QuizQuestion>[];

    if (ayahs.length >= 4) {
      final count = min(5, ayahs.length - 1);
      final indices = List<int>.generate(ayahs.length - 1, (i) => i)..shuffle(rng);

      for (int i = 0; i < count; i++) {
        final idx = indices[i];
        final current = ayahs[idx];
        final next = ayahs[idx + 1];

        final distractors = <String>[];
        for (final candidate in ayahs) {
          if (candidate.number != next.number && distractors.length < 2) {
            distractors.add(candidate.text);
          }
        }
        final opts = [next.text, ...distractors]..shuffle(rng);
        final words = current.text.split(' ');
        final prompt = words.length > 3
            ? '${words.take(3).join(' ')} ...'
            : current.text;

        list.add(
          _QuizQuestion(
            surahNumber: surah.number,
            surahName: surah.name,
            ayahNumber: next.number,
            prompt: prompt,
            correctAnswer: next.text,
            options: opts,
          ),
        );
      }
    }

    setState(() {
      _questions = list;
      _qIndex = 0;
      _selectedOption = null;
      _isCorrect = null;
      _correctCount = 0;
      _earnedPoints = 0;
      _finished = false;
    });
  }

  Future<void> _checkAnswer() async {
    if (_selectedOption == null || _questions.isEmpty) return;
    final q = _questions[_qIndex];
    final ok = _selectedOption == q.correctAnswer;
    setState(() {
      _isCorrect = ok;
      if (ok) {
        _correctCount++;
        _earnedPoints += 20;
      }
    });
    if (ok) {
      await StorageService.toggleSavedAyah(q.surahNumber, q.ayahNumber);
      widget.onProgressChanged();
    }
  }

  Future<void> _nextQuestion() async {
    if (_qIndex + 1 < _questions.length) {
      setState(() {
        _qIndex++;
        _selectedOption = null;
        _isCorrect = null;
      });
    } else {
      final score = _questions.isEmpty
          ? 0
          : ((_correctCount / _questions.length) * 100).round();
      await StorageService.recordQuizResult(
        scorePercent: score,
        earnedPoints: _earnedPoints,
      );
      widget.onProgressChanged();
      if (mounted) setState(() => _finished = true);
    }
  }

  Future<void> _playRecitationRange() async {
    setState(() => _reciteStatus = null);
    if (_isPlayingRef) {
      await AudioService.instance.pause();
      if (mounted) setState(() => _isPlayingRef = false);
      return;
    }

    setState(() => _isPlayingRef = true);
    try {
      await AudioService.instance.playAyah(
        reciterId: widget.reciterId,
        surahNumber: _reciteSurah,
        ayahNumber: _fromAyah,
      );
      widget.onProgressChanged();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPlayingRef = false;
          _reciteStatus = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = widget.isDark ? AppTheme.cardDark : Colors.white;
    final textColor = widget.isDark ? AppTheme.inkDark : AppTheme.inkLight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: widget.isDark ? AppTheme.emeraldDark : AppTheme.paper,
        appBar: AppBar(
          title: const Text('الاختبارات والتسميع'),
          bottom: TabBar(
            controller: _tabs,
            indicatorColor: AppTheme.gold,
            tabs: const [
              Tab(text: 'اختبارات الحفظ'),
              Tab(text: 'التسميع الصوتي'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabs,
          children: [
            _buildQuizTab(cardBg, textColor),
            _buildRecitationTab(cardBg, textColor),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizTab(Color cardBg, Color textColor) {
    if (_questions.isEmpty) {
      return const Center(child: Text('لا توجد أسئلة كافية لهذه السورة.'));
    }

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _quizSurah,
                decoration: const InputDecoration(
                  labelText: 'اختر السورة للاختبار',
                  border: OutlineInputBorder(),
                ),
                items: widget.surahs
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.number,
                        child: Text(s.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  _quizSurah = v;
                  _generateQuiz();
                },
              ),
            ),
            const SizedBox(width: 10),
            Chip(
              label: Text('النقاط: $_earnedPoints'),
              backgroundColor: AppTheme.gold.withValues(alpha: 0.25),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_finished) ...[
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.gold, width: 1.5),
            ),
            child: Column(
              children: [
                const Icon(Icons.emoji_events_rounded, color: AppTheme.gold, size: 54),
                const SizedBox(height: 10),
                Text(
                  'أجبت بشكل صحيح على $_correctCount من ${_questions.length}',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text('النقاط المكتسبة: $_earnedPoints'),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.emerald,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _generateQuiz,
                  child: const Text('اختبار جديد'),
                ),
              ],
            ),
          ),
        ] else ...[
          Builder(
            builder: (_) {
              final q = _questions[_qIndex];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.gold.withValues(alpha: 0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'السؤال ${_qIndex + 1} من ${_questions.length} • ${q.surahName}',
                      style: const TextStyle(
                        color: AppTheme.emerald,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'اختر الآية التالية (${q.ayahNumber}) بعد: ${q.prompt}',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...q.options.asMap().entries.map((entry) {
                      final letter = ['أ', 'ب', 'ج'][entry.key % 3];
                      final opt = entry.value;
                      final selected = _selectedOption == opt;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: _isCorrect == null
                              ? () => setState(() => _selectedOption = opt)
                              : null,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppTheme.emerald.withValues(alpha: 0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? AppTheme.emerald
                                    : AppTheme.gold.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor:
                                      selected ? AppTheme.emerald : AppTheme.gold,
                                  child: Text(
                                    letter,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    opt,
                                    style: TextStyle(color: textColor, fontSize: 15),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    if (_isCorrect != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _isCorrect!
                            ? 'إجابة صحيحة! +20 نقطة وحُفظت الآية.'
                            : 'الإجابة الصحيحة: ${q.correctAnswer}',
                        style: TextStyle(
                          color: _isCorrect! ? Colors.green.shade700 : Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.emerald,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _isCorrect == null
                                ? (_selectedOption == null ? null : _checkAnswer)
                                : _nextQuestion,
                            child: Text(
                              _isCorrect == null ? 'تحقق من الإجابة' : 'السؤال التالي',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        TextButton(
                          onPressed: _nextQuestion,
                          child: const Text('تخطي'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildRecitationTab(Color cardBg, Color textColor) {
    final surah = widget.surahs.firstWhere(
      (s) => s.number == _reciteSurah,
      orElse: () => widget.surahs.first,
    );
    final maxAyah = surah.ayahs.length;
    final reciter = AudioService.reciterById(widget.reciterId);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.gold.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _reciteSurah,
                decoration: const InputDecoration(
                  labelText: 'اختر السورة',
                  border: OutlineInputBorder(),
                ),
                items: widget.surahs
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.number,
                        child: Text('${s.name} • ${s.ayahs.length} آية'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _reciteSurah = v;
                    _fromAyah = 1;
                    _toAyah = 5;
                  });
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _fromAyah.clamp(1, maxAyah),
                      decoration: const InputDecoration(
                        labelText: 'من الآية',
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(
                        maxAyah,
                        (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                      ),
                      onChanged: (v) {
                        if (v != null) setState(() => _fromAyah = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _toAyah.clamp(1, maxAyah),
                      decoration: const InputDecoration(
                        labelText: 'إلى الآية',
                        border: OutlineInputBorder(),
                      ),
                      items: List.generate(
                        maxAyah,
                        (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                      ),
                      onChanged: (v) {
                        if (v != null) setState(() => _toAyah = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('القارئ: ${reciter.name} • ${reciter.riwaya}'),
              const SizedBox(height: 14),
              Center(
                child: CircleAvatar(
                  radius: 38,
                  backgroundColor: AppTheme.gold,
                  child: IconButton(
                    iconSize: 38,
                    icon: Icon(
                      _isPlayingRef ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: AppTheme.emeraldDark,
                    ),
                    onPressed: _playRecitationRange,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  'سيقرأ القارئ من الآية $_fromAyah إلى ${_toAyah.clamp(_fromAyah, maxAyah)} ثم أكمل أنت بصوتك',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textColor.withValues(alpha: 0.75)),
                ),
              ),
              if (_reciteStatus != null) ...[
                const SizedBox(height: 8),
                Text(
                  _reciteStatus!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
