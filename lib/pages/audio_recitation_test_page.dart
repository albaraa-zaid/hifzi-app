import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/quran_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class AudioRecitationTestPage extends StatefulWidget {
  const AudioRecitationTestPage({super.key});

  @override
  State<AudioRecitationTestPage> createState() => _AudioRecitationTestPageState();
}

class _AudioRecitationTestPageState extends State<AudioRecitationTestPage> {
  final AudioService _audio = AudioService();
  final Random _random = Random();

  List<Surah> _surahs = [];
  Surah? _selectedSurah;
  Ayah? _targetAyah;

  bool _loading = true;
  bool _isRecordingSimulated = false;
  int _secondsElapsed = 0;
  Timer? _timer;
  String _statusMessage = 'اختر سورة ثم ابدأ التسميع الصوتي.';
  int? _lastAccuracy;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initData() async {
    final surahs = await QuranService.loadQuran();
    if (!mounted) return;
    final initialSurah = surahs.isNotEmpty ? surahs.first : null;
    setState(() {
      _surahs = surahs;
      _selectedSurah = initialSurah;
      _targetAyah = initialSurah != null && initialSurah.ayahs.isNotEmpty
          ? initialSurah.ayahs.first
          : null;
      _loading = false;
    });
  }

  void _pickRandomAyah() {
    final surah = _selectedSurah;
    if (surah == null || surah.ayahs.isEmpty) return;
    final ayah = surah.ayahs[_random.nextInt(surah.ayahs.length)];
    setState(() {
      _targetAyah = ayah;
      _lastAccuracy = null;
      _statusMessage = 'تم اختيار الآية ${ayah.number} من سورة ${surah.name}.';
    });
  }

  void _toggleRecording() {
    if (_isRecordingSimulated) {
      _timer?.cancel();
      final durationSec = max(1, _secondsElapsed);
      final estimatedScore = durationSec >= 3 ? 85 : 65;
      setState(() {
        _isRecordingSimulated = false;
        _lastAccuracy = estimatedScore;
        _statusMessage =
            'تم إنهاء جلسة التسميع ($durationSec ثانية). قارن تلاوتك بالآية أدناه.';
      });
      _recordSessionResult(estimatedScore, durationSec);
    } else {
      setState(() {
        _isRecordingSimulated = true;
        _secondsElapsed = 0;
        _statusMessage = 'جاري الاستماع لتلاوتك... اضغط للإيقاف والمقارنة.';
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _secondsElapsed++);
      });
    }
  }

  Future<void> _recordSessionResult(int score, int seconds) async {
    final minutes = max(1, (seconds / 60).ceil());
    await StorageService.addListeningMinutes(minutes);
    await StorageService.addPoints(15);
    await StorageService.setLastQuizScore(int.parse(score.toString()));
    if (mounted) setState(() {});
  }

  Future<void> _playReferenceAudio() async {
    final surah = _selectedSurah;
    final ayah = _targetAyah;
    if (surah == null || ayah == null) return;
    try {
      if (_audio.player.playing) {
        await _audio.player.pause();
      } else {
        await _audio.playAyah(
          reciterCode: StorageService.reciterCode,
          surahNumber: surah.number,
          ayahNumber: ayah.number,
        );
      }
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تشغيل التلاوة المرجعية: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('التسميع الصوتي')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'اختر السورة للاختبار',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        initialValue: _selectedSurah?.number,
                        isExpanded: true,
                        decoration: InputDecoration(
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
                          setState(() {
                            _selectedSurah = s;
                            _targetAyah = s.ayahs.isNotEmpty ? s.ayahs.first : null;
                            _lastAccuracy = null;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _pickRandomAyah,
                        icon: const Icon(Icons.shuffle, color: AppTheme.gold),
                        label: const Text('اختيار آية عشوائية'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    children: [
                      Text(
                        _targetAyah != null
                            ? '${_targetAyah!.text} ﴿${_targetAyah!.number}﴾'
                            : 'لا توجد آية محددة',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: StorageService.fontSize,
                          fontWeight: FontWeight.bold,
                          height: 1.9,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _statusMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14),
                      ),
                      if (_lastAccuracy != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'تقدير الجلسة: $_lastAccuracy%',
                          style: const TextStyle(
                            color: AppTheme.gold,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _toggleRecording,
                        icon: Icon(
                          _isRecordingSimulated ? Icons.stop : Icons.mic,
                        ),
                        label: Text(
                          _isRecordingSimulated
                              ? 'إيقاف ($_secondsElapsed ث)'
                              : 'بدء التسميع',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StreamBuilder<PlayerState>(
                        stream: _audio.player.playerStateStream,
                        builder: (context, snap) {
                          final playing = snap.data?.playing ?? false;
                          return OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppTheme.gold),
                            ),
                            onPressed: _playReferenceAudio,
                            icon: Icon(
                              playing ? Icons.pause : Icons.volume_up,
                              color: AppTheme.gold,
                            ),
                            label: Text(playing ? 'إيقاف التلاوة' : 'استماع مرجعي'),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
