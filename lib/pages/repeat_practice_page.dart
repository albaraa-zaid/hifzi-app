import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class RepeatPracticePage extends StatefulWidget {
  final Surah surah;
  final int initialIndex;
  const RepeatPracticePage({super.key, required this.surah, this.initialIndex = 0});
  @override
  State<RepeatPracticePage> createState() => _RepeatPracticePageState();
}

class _RepeatPracticePageState extends State<RepeatPracticePage> {
  final AudioService _audio = AudioService();
  late int _index;
  int _targetRepeats = 5, _completedRepeats = 0;
  double _speed = 1.0;
  bool _hideText = false, _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(
      0,
      widget.surah.ayahs.isEmpty ? 0 : widget.surah.ayahs.length - 1,
    );
  }

  Ayah? get _ayah =>
      widget.surah.ayahs.isEmpty ? null : widget.surah.ayahs[_index];

  Future<void> _playCycle() async {
    final ayah = _ayah;
    if (ayah == null) return;
    if (_isPlaying) {
      await _audio.player.pause();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }
    setState(() => _isPlaying = true);
    try {
      while (_completedRepeats < _targetRepeats && mounted && _isPlaying) {
        await _audio.playSurah(
          reciterCode: StorageService.reciterCode,
          surahNumber: widget.surah.number,
          speed: _speed,
        );
        if (!mounted || !_isPlaying) break;
        setState(() => _completedRepeats++);
        await StorageService.addPoints(2);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('تعذر التشغيل: $e')));
      }
    } finally {
      if (mounted) setState(() => _isPlaying = false);
    }
  }

  void _moveAyah(int delta) {
    if (widget.surah.ayahs.isEmpty) return;
    setState(() {
      _index = (_index + delta).clamp(0, widget.surah.ayahs.length - 1);
      _completedRepeats = 0;
      _isPlaying = false;
    });
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ayah = _ayah;
    final isMem = ayah != null &&
        StorageService.isMemorized(widget.surah.number, ayah.number);

    return Scaffold(
      body: Column(
        children: [
          IslamicCurvedHeader(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.lightGold),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('تكرار الحفظ', style: TextStyle(color: AppTheme.lightGold, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('${widget.surah.name} • آية ${ayah?.number ?? 1}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(_hideText ? Icons.visibility_off : Icons.visibility, color: AppTheme.lightGold),
                    onPressed: () => setState(() => _hideText = !_hideText),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.emeraldCardDecoration(),
                  child: Column(
                    children: [
                      Text('$_completedRepeats / $_targetRepeats', style: const TextStyle(color: AppTheme.lightGold, fontSize: 32, fontWeight: FontWeight.bold)),
                      const Text('دورات التكرار المكتملة', style: TextStyle(color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: _targetRepeats == 0 ? 0 : (_completedRepeats / _targetRepeats).clamp(0.0, 1.0),
                        color: AppTheme.gold, backgroundColor: Colors.white24, minHeight: 8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Text(
                    ayah == null ? '' : (_hideText ? '••••• (مخفية للاختبار)' : '${ayah.text} ﴿${ayah.number}﴾'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: StorageService.fontSize, height: 1.9, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final n in [3, 5, 7, 10, 20])
                            ChoiceChip(
                              label: Text('${n}x'), selected: _targetRepeats == n, selectedColor: AppTheme.gold,
                              onSelected: (_) => setState(() { _targetRepeats = n; _completedRepeats = 0; }),
                            ),
                        ],
                      ),
                      const GoldOrnamentDivider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DropdownButton<double>(
                            value: _speed,
                            items: const [0.75, 1.0, 1.25].map((s) => DropdownMenuItem(value: s, child: Text('السرعة ${s}x'))).toList(),
                            onChanged: (v) { if (v != null) setState(() => _speed = v); },
                          ),
                          if (ayah != null)
                            OutlinedButton.icon(
                              onPressed: () async { await StorageService.toggleMemorized(widget.surah.number, ayah.number); if (mounted) setState(() {}); },
                              icon: Icon(isMem ? Icons.check_circle : Icons.bookmark_add, color: AppTheme.gold),
                              label: Text(isMem ? 'محفوظة' : 'تثبيت الحفظ'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          IconButton(onPressed: () => _moveAyah(-1), icon: const Icon(Icons.chevron_right, size: 32)),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _playCycle,
                              icon: StreamBuilder<PlayerState>(
                                stream: _audio.player.playerStateStream,
                                builder: (_, __) => Icon(_isPlaying ? Icons.pause : Icons.repeat),
                              ),
                              label: Text(_isPlaying ? 'إيقاف التكرار' : 'بدء التكرار'),
                            ),
                          ),
                          IconButton(onPressed: () => _moveAyah(1), icon: const Icon(Icons.chevron_left, size: 32)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
