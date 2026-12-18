import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/reciter_model.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/quran_service.dart';
import '../services/reciters_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class AudioRecitationTestPage extends StatefulWidget {
  const AudioRecitationTestPage({super.key});

  @override
  State<AudioRecitationTestPage> createState() => _AudioRecitationTestPageState();
}

class _AudioRecitationTestPageState extends State<AudioRecitationTestPage> {
  final AudioService _audio = AudioService();

  List<Surah> _surahs = [];
  Surah? _selectedSurah;
  Reciter _selectedReciter = kReciters.first;

  int _fromAyah = 1;
  int _toAyah = 3;

  String _phase = 'ready'; // ready | reciter_playing | user_reciting | completed
  bool _isReciterPaused = false;
  bool _showExpectedVerses = false;
  int _earnedPoints = 0;

  @override
  void initState() {
    super.initState();
    _selectedReciter = kReciters.firstWhere(
      (r) => r.code == StorageService.reciterCode,
      orElse: () => kReciters.first,
    );
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    final surahs = await QuranService.loadQuran();
    if (!mounted) return;
    final first = surahs.isNotEmpty ? surahs.first : null;
    setState(() {
      _surahs = surahs;
      _selectedSurah = first;
      _fromAyah = 1;
      _toAyah = first != null ? (first.ayahs.length >= 3 ? 3 : first.ayahs.length) : 1;
    });
  }

  void _onSurahChanged(Surah surah) {
    final maxAyah = surah.ayahs.length;
    setState(() {
      _selectedSurah = surah;
      _fromAyah = 1;
      _toAyah = maxAyah >= 3 ? 3 : maxAyah;
      _phase = 'ready';
      _isReciterPaused = false;
      _showExpectedVerses = false;
    });
  }

  Future<void> _startReciterThenPause() async {
    final surah = _selectedSurah;
    if (surah == null) return;

    setState(() {
      _phase = 'reciter_playing';
      _isReciterPaused = false;
    });

    try {
      await StorageService.setReadingRange(
        surahNumber: surah.number,
        fromAyah: _fromAyah,
        toAyah: _toAyah,
      );
      await _audio.playSurah(
        reciterCode: _selectedReciter.code,
        surahNumber: surah.number,
      );
      if (!mounted) return;
      await _audio.player.pause();
      setState(() {
        _phase = 'user_reciting';
        _isReciterPaused = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _phase = 'ready');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تشغيل صوت القارئ: $e')),
      );
    }
  }

  Future<void> _togglePlayPause() async {
    if (_phase == 'reciter_playing') {
      if (_audio.player.playing) {
        await _audio.player.pause();
        setState(() => _isReciterPaused = true);
      } else {
        await _audio.player.play();
        setState(() => _isReciterPaused = false);
      }
      return;
    }

    if (_phase == 'user_reciting') {
      setState(() => _phase = 'completed');
      await _finishAndAwardPoints();
      return;
    }

    await _startReciterThenPause();
  }

  Future<void> _finishAndAwardPoints() async {
    final count = (_toAyah - _fromAyah + 1).clamp(1, 20);
    final awarded = count * 15;
    await StorageService.setPoints(StorageService.points + awarded);
    await StorageService.setLastQuizScore('تسميع صوتي: +$awarded نقطة');
    await StorageService.recordTodayActivity(ayahsDelta: count);
    if (!mounted) return;
    setState(() {
      _phase = 'completed';
      _earnedPoints = awarded;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('أحسنت! تمت إضافة $awarded نقطة إلى حسابك.')),
    );
  }

  @override
  void dispose() {
    _audio.player.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surah = _selectedSurah;
    final maxAyah = surah?.ayahs.length ?? 1;
    final nextAyahNumber = (_toAyah + 1 <= maxAyah) ? _toAyah + 1 : maxAyah;

    final expectedVerses = surah == null
        ? const <Ayah>[]
        : surah.ayahs
            .where((a) => a.number >= nextAyahNumber && a.number <= (nextAyahNumber + 2).clamp(1, maxAyah))
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('التسميع الصوتي')),
      body: surah == null
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // اختيار السورة + من الآية + إلى الآية + القارئ
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'إعداد جلسة التسميع الصوتي',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: surah.number,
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
                          final found = _surahs.firstWhere((s) => s.number == num);
                          _onSurahChanged(found);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _fromAyah.clamp(1, maxAyah),
                              decoration: InputDecoration(
                                labelText: 'من الآية',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: List.generate(
                                maxAyah,
                                (i) => DropdownMenuItem<int>(
                                  value: i + 1,
                                  child: Text('آية ${i + 1}'),
                                ),
                              ),
                              onChanged: (val) {
                                if (val == null) return;
                                setState(() {
                                  _fromAyah = val;
                                  if (_toAyah < _fromAyah) _toAyah = _fromAyah;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _toAyah.clamp(_fromAyah, maxAyah),
                              decoration: InputDecoration(
                                labelText: 'إلى الآية',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              items: List.generate(
                                maxAyah - _fromAyah + 1,
                                (i) {
                                  final n = _fromAyah + i;
                                  return DropdownMenuItem<int>(
                                    value: n,
                                    child: Text('آية $n'),
                                  );
                                },
                              ),
                              onChanged: (val) {
                                if (val == null) return;
                                setState(() => _toAyah = val);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedReciter.code,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'القارئ (30 قارئاً)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: kReciters
                            .map(
                              (r) => DropdownMenuItem<String>(
                                value: r.code,
                                child: Text('${r.name} • ${r.narration}'),
                              ),
                            )
                            .toList(),
                        onChanged: (code) async {
                          if (code == null) return;
                          final r = kReciters.firstWhere((item) => item.code == code);
                          setState(() => _selectedReciter = r);
                          await StorageService.setReciterCode(r.code);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // موجات الصوت + حالة التسميع + أزرار التحكم
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _phase == 'reciter_playing'
                            ? 'القارئ يقرأ من الآية $_fromAyah إلى $_toAyah ثم يتوقف...'
                            : _phase == 'user_reciting'
                                ? 'دورك الآن: أكمل التسميع بصوتك بدءاً من الآية $nextAyahNumber'
                                : _phase == 'completed'
                                    ? 'تم إنهاء التسميع • النقاط المكتسبة: $_earnedPoints'
                                    : 'جاهز: سيقرأ القارئ من $_fromAyah إلى $_toAyah ثم تكمل أنت',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppTheme.gold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      StreamBuilder<PlayerState>(
                        stream: _audio.player.playerStateStream,
                        builder: (context, snap) {
                          final active =
                              (snap.data?.playing ?? false) || _phase == 'user_reciting';
                          return SizedBox(
                            height: 48,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(20, (i) {
                                final h = active
                                    ? (10 + ((i * 13) % 34)).toDouble()
                                    : 8.0;
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.symmetric(horizontal: 2),
                                  width: 5,
                                  height: h,
                                  decoration: BoxDecoration(
                                    color: _phase == 'user_reciting'
                                        ? AppTheme.primaryGreen
                                        : AppTheme.gold,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                );
                              }),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AppTheme.primaryGreen,
                            child: IconButton(
                              iconSize: 32,
                              icon: Icon(
                                (_phase == 'reciter_playing' && !_isReciterPaused)
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: AppTheme.lightGold,
                              ),
                              onPressed: _togglePlayPause,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _startReciterThenPause,
                              icon: const Icon(Icons.mic_rounded),
                              label: const Text('ابدأ التسميع'),
                            ),
                          ),
                        ],
                      ),
                      if (_phase == 'user_reciting') ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.gold),
                          ),
                          onPressed: _finishAndAwardPoints,
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('إنهاء التسميع وحساب النقاط'),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // مراجعة الآيات التالية بعد التسميع (مخفية افتراضياً لعدم الغش)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'الآيات التالية للمراجعة',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () => setState(
                              () => _showExpectedVerses = !_showExpectedVerses,
                            ),
                            child: Text(
                              _showExpectedVerses ? 'إخفاء' : 'إظهار للتحقق',
                            ),
                          ),
                        ],
                      ),
                      if (_showExpectedVerses)
                        ...expectedVerses.map(
                          (a) => Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '﴿${a.number}﴾ ${a.text}',
                              style: const TextStyle(fontSize: 16, height: 1.8),
                            ),
                          ),
                        )
                      else
                        const Text(
                          'مخفية أثناء التسميع للحفاظ على اختبار حقيقي.',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
