import 'package:flutter/material.dart';
import '../models/quiz_model.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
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
  List<Surah> _allSurahs = [];
  bool _loadingSurahs = true;

  QuizType? _activeType;
  List<QuizQuestion> _questions = [];
  int _qIndex = 0;
  int _score = 0;
  int? _selectedOption;
  bool _checkedCurrent = false;
  bool _finished = false;
  List<String> _dragOrder = [];

  @override
  void initState() {
    super.initState();
    _initQuran();
  }

  Future<void> _initQuran() async {
    final surahs = await QuranService.loadQuran();
    if (!mounted) return;
    setState(() {
      _allSurahs = surahs;
      _loadingSurahs = false;
    });
  }

  void _startQuiz(QuizType type) {
    final generated = QuizGenerator.generate(type, _allSurahs);
    if (generated.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('افتح سورة واحدة على الأقل من المصحف أولاً ليتم توليد الاختبار منها.'),
        ),
      );
      return;
    }

    setState(() {
      _activeType = type;
      _questions = generated;
      _qIndex = 0;
      _score = 0;
      _selectedOption = null;
      _checkedCurrent = false;
      _finished = false;
      _dragOrder = List<String>.from(generated.first.orderedParts)..shuffle();
    });
  }

  Future<void> _checkAnswer() async {
    if (_checkedCurrent) return;
    final q = _questions[_qIndex];
    bool isCorrect = false;

    if (q.type == QuizType.orderAyahs) {
      isCorrect = _listEquals(_dragOrder, q.orderedParts);
    } else {
      isCorrect = _selectedOption == q.correctIndex;
    }

    if (isCorrect) {
      _score++;
      await StorageService.setPoints(StorageService.points + 15);
    }

    setState(() => _checkedCurrent = true);
  }

  Future<void> _nextQuestion() async {
    if (_qIndex + 1 < _questions.length) {
      final nextIdx = _qIndex + 1;
      setState(() {
        _qIndex = nextIdx;
        _selectedOption = null;
        _checkedCurrent = false;
        _dragOrder = List<String>.from(_questions[nextIdx].orderedParts)..shuffle();
      });
    } else {
      final resultText = '$_score / ${_questions.length}';
      await StorageService.setLastQuizScore(resultText);
      setState(() => _finished = true);
    }
  }

  bool _listEquals(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_loadingSurahs) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.gold)),
      );
    }

    if (_activeType == null) {
      final openedCount = StorageService.openedSurahs.length;
      final quizItems = [
        (QuizType.completeAyah, '1. أكمل الآية', '10 أسئلة', Icons.edit_note_rounded),
        (QuizType.orderAyahs, '2. ترتيب الآيات', '8 أسئلة • سحب وإفلات', Icons.swap_vert_rounded),
        (QuizType.listening, '3. اختبار الاستماع', '7 أسئلة • اسمع واختر السورة', Icons.headphones_rounded),
        (QuizType.chooseSurah, '4. اختر السورة', '10 أسئلة', Icons.menu_book_rounded),
        (QuizType.hideAyah, '5. أخفِ الآية', '8 أسئلة • سمع من ذاكرتك', Icons.visibility_off_rounded),
      ];

      return Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 46, 20, 22),
              decoration: const BoxDecoration(
                color: AppTheme.primaryGreen,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
                border: Border(bottom: BorderSide(color: AppTheme.gold, width: 2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الاختبارات والتسميع',
                    style: TextStyle(
                      color: AppTheme.lightGold,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '43 سؤالاً في 5 أنواع • السور المفتوحة حالياً: $openedCount',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: quizItems.map((item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: AppTheme.ornateFrame(isDark: isDark),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryGreen,
                        child: Icon(item.$4, color: AppTheme.lightGold),
                      ),
                      title: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(item.$3),
                      trailing: const Icon(Icons.chevron_left_rounded, color: AppTheme.gold),
                      onTap: () => _startQuiz(item.$1),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }

    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('نتيجة الاختبار')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'أتممت الاختبار بنجاح',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  'النتيجة الحقيقية: $_score من ${_questions.length}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    color: AppTheme.gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => setState(() => _activeType = null),
                  child: const Text('العودة إلى قائمة الاختبارات'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = _questions[_qIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('السؤال ${_qIndex + 1} من ${_questions.length}'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => setState(() => _activeType = null),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${q.surahName} • نقاطك: ${StorageService.points}',
                  style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  q.prompt,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, height: 1.7),
                ),
                if (q.type == QuizType.listening) ...[
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => AudioService().playSurah(
                      reciterCode: StorageService.reciterCode,
                      surahNumber: q.surahNumber,
                    ),
                    icon: const Icon(Icons.volume_up),
                    label: const Text('استمع للتلاوة'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (q.type == QuizType.orderAyahs)
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorder: (oldIndex, newIndex) {
                if (_checkedCurrent) return;
                setState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final item = _dragOrder.removeAt(oldIndex);
                  _dragOrder.insert(newIndex, item);
                });
              },
              children: [
                for (int i = 0; i < _dragOrder.length; i++)
                  Container(
                    key: ValueKey('drag_$i${_dragOrder[i]}'),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: AppTheme.ornateFrame(isDark: isDark),
                    child: ListTile(
                      leading: const Icon(Icons.drag_handle, color: AppTheme.gold),
                      title: Text(_dragOrder[i], style: const TextStyle(fontSize: 16)),
                    ),
                  ),
              ],
            )
          else
            ...List.generate(q.options.length, (idx) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: AppTheme.ornateFrame(isDark: isDark),
                child: RadioListTile<int>(
                  value: idx,
                  groupValue: _selectedOption,
                  activeColor: AppTheme.primaryGreen,
                  onChanged: _checkedCurrent
                      ? null
                      : (v) => setState(() => _selectedOption = v),
                  title: Text(q.options[idx], style: const TextStyle(fontSize: 16)),
                ),
              );
            }),
          const SizedBox(height: 10),
          if (!_checkedCurrent)
            ElevatedButton(
              onPressed: _checkAnswer,
              child: const Text('تحقق من الإجابة'),
            )
          else ...[
            if (q.hiddenOrFullAyah != null)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: AppTheme.ornateFrame(isDark: isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'الآية الصحيحة للمراجعة:',
                      style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      q.hiddenOrFullAyah!,
                      style: const TextStyle(fontSize: 17, height: 1.8),
                    ),
                  ],
                ),
              ),
            ElevatedButton(
              onPressed: _nextQuestion,
              child: Text(
                _qIndex + 1 < _questions.length ? 'السؤال التالي' : 'عرض النتيجة النهائية',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
