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
  List<Surah> _surahs = [];
  Surah? _surah;
  int _ayahIndex = 0, _tested = 0, _passed = 0;
  bool _loading = true, _revealed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await QuranService.loadQuran();
    if (!mounted) return;
    setState(() {
      _surahs = list;
      _surah = list.isNotEmpty ? list.first : null;
      _loading = false;
    });
  }

  Ayah? get _currentAyah {
    final s = _surah;
    if (s == null || s.ayahs.isEmpty) return null;
    return s.ayahs[_ayahIndex.clamp(0, s.ayahs.length - 1)];
  }

  Future<void> _playHint() async {
    final s = _surah;
    if (s == null) return;
    try {
      await _audio.playSurah(
        reciterCode: StorageService.reciterCode, surahNumber: s.number,
      );
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر التشغيل: $e')));
    }
  }

  Future<void> _recordResult(bool ok) async {
    final ayah = _currentAyah;
    setState(() { _tested++; if (ok) _passed++; });
    if (ok) {
      await StorageService.addPoints(15);
      await StorageService.recordTodayActivity(quizDelta: 1);
      if (_surah != null && ayah != null && !StorageService.isMemorized(_surah!.number, ayah.number)) {
        await StorageService.toggleMemorized(_surah!.number, ayah.number);
      }
    }
    _next();
  }

  void _next() {
    final count = _surah?.ayahs.length ?? 1;
    setState(() { _ayahIndex = (_ayahIndex + 1) % count; _revealed = false; });
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ayah = _currentAyah;
    final pct = _tested == 0 ? 0 : ((_passed / _tested) * 100).round();

    return Scaffold(
      body: Column(
        children: [
          IslamicCurvedHeader(
            title: 'اختبار التسميع الصوتي',
            subtitle: 'النجاح: $_passed / $_tested ($pct%)',
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
                : ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: AppTheme.ornateFrame(isDark: isDark),
                        child: DropdownButtonFormField<int>(
                          initialValue: _surah?.number,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'اختر السورة',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: _surahs.map((s) => DropdownMenuItem(value: s.number, child: Text('${s.number}. ${s.name}'))).toList(),
                          onChanged: (n) {
                            if (n == null) return;
                            setState(() {
                              _surah = _surahs.firstWhere((item) => item.number == n);
                              _ayahIndex = 0;
                              _revealed = false;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: AppTheme.emeraldCardDecoration,
                        child: Column(
                          children: [
                            Text(
                              '${_surah?.name ?? ''} • آية ${ayah?.number ?? 1}',
                              style: const TextStyle(color: AppTheme.lightGold, fontWeight: FontWeight.bold),
                            ),
                            const GoldOrnamentDivider(),
                            Text(
                              ayah == null ? '' : (_revealed ? '${ayah.text} ﴿${ayah.number}﴾' : 'سمّع الآية بصوتك ثم اكشف النص'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _revealed ? StorageService.fontSize : 16,
                                height: 1.9,
                                fontWeight: _revealed ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _playHint,
                                  icon: StreamBuilder<PlayerState>(
                                    stream: _audio.player.playerStateStream,
                                    builder: (_, s) => Icon((s.data?.playing ?? false) ? Icons.pause : Icons.volume_up),
                                  ),
                                  label: const Text('استماع تلميح'),
                                ),
                                const SizedBox(width: 10),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.lightGold,
                                    side: const BorderSide(color: AppTheme.lightGold),
                                  ),
                                  onPressed: () => setState(() => _revealed = !_revealed),
                                  icon: Icon(_revealed ? Icons.visibility_off : Icons.visibility),
                                  label: Text(_revealed ? 'إخفاء' : 'كشف الآية'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _recordResult(true),
                              icon: const Icon(Icons.check_circle),
                              label: const Text('أتقنت التسميع'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _recordResult(false),
                              icon: const Icon(Icons.replay),
                              label: const Text('أحتاج مراجعة'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
