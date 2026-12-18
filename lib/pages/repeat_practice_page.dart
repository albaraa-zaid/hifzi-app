import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class RepeatPracticePage extends StatefulWidget {
  final Surah surah;
  final int initialIndex;

  const RepeatPracticePage({
    super.key,
    required this.surah,
    this.initialIndex = 0,
  });

  @override
  State<RepeatPracticePage> createState() => _RepeatPracticePageState();
}

class _RepeatPracticePageState extends State<RepeatPracticePage> {
  final AudioService _audio = AudioService();

  late int _ayahIndex;
  int _repeatTarget = 3; // 1, 3, 5, 10
  int _currentRepeat = 0;
  double _speed = 1.0;

  bool _repeatAyah = true;
  bool _repeatSurah = false;
  bool _hideAyah = false;
  bool _memorizationTestMode = false;
  bool _isRunning = false;
  bool _revealedInTest = false;

  @override
  void initState() {
    super.initState();
    _ayahIndex = widget.initialIndex.clamp(0, widget.surah.ayahs.length - 1);
  }

  Ayah get _currentAyah => widget.surah.ayahs[_ayahIndex];

  Future<void> _startRepeat() async {
    if (_isRunning) {
      await _audio.player.pause();
      setState(() => _isRunning = false);
      return;
    }

    setState(() {
      _isRunning = true;
      _currentRepeat = 0;
    });

    try {
      final loops = _repeatAyah ? _repeatTarget : 1;
      for (int i = 0; i < loops; i++) {
        if (!mounted || !_isRunning) break;
        setState(() => _currentRepeat = i + 1);
        await _audio.playSurah(
          reciterCode: StorageService.reciterCode,
          surahNumber: widget.surah.number,
          speed: _speed,
          loopSurah: _repeatSurah,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تشغيل التكرار: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isRunning = false);
      }
    }
  }

  void _stepAyah(int delta) {
    final next = (_ayahIndex + delta).clamp(0, widget.surah.ayahs.length - 1);
    setState(() {
      _ayahIndex = next;
      _currentRepeat = 0;
      _revealedInTest = false;
    });
  }

  Future<void> _resetPractice() async {
    await _audio.player.stop();
    setState(() {
      _isRunning = false;
      _currentRepeat = 0;
      _revealedInTest = false;
    });
  }

  Future<void> _markMemorizedInTest() async {
    await StorageService.toggleMemorized(
      widget.surah.number,
      _currentAyah.number,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تسجيل حفظ الآية وإضافة النقاط')),
    );
    _stepAyah(1);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ayah = _currentAyah;
    final shouldMask = (_hideAyah || _memorizationTestMode) && !_revealedInTest;

    return Scaffold(
      appBar: AppBar(
        title: Text('نظام التكرار • ${widget.surah.name}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // السورة + الآية + تكرار 3/5
          Container(
            padding: const EdgeInsets.all(18),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${widget.surah.name} • الآية ${ayah.number}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.gold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'تكرار $_currentRepeat/$_repeatTarget',
                        style: const TextStyle(
                          color: AppTheme.lightGold,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  shouldMask
                      ? '••••• الآية مخفية •••••'
                      : '${ayah.text} ﴿${ayah.number}﴾',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: StorageService.fontSize,
                    fontWeight: FontWeight.bold,
                    height: 1.9,
                  ),
                ),
                if (!shouldMask && ayah.translation.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    ayah.translation,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
                if (shouldMask) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _revealedInTest = true),
                    icon: const Icon(Icons.visibility),
                    label: const Text('إظهار الآية للتحقق'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // أزرار: السابق / التالي / تشغيل / إعادة + سرعة 1.0x
          Container(
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      tooltip: 'السابق',
                      icon: const Icon(Icons.skip_previous_rounded, size: 30),
                      onPressed: _ayahIndex > 0 ? () => _stepAyah(-1) : null,
                    ),
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.primaryGreen,
                      child: IconButton(
                        iconSize: 30,
                        icon: Icon(
                          _isRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: AppTheme.lightGold,
                        ),
                        onPressed: _startRepeat,
                      ),
                    ),
                    IconButton(
                      tooltip: 'التالي',
                      icon: const Icon(Icons.skip_next_rounded, size: 30),
                      onPressed: _ayahIndex < widget.surah.ayahs.length - 1
                          ? () => _stepAyah(1)
                          : null,
                    ),
                    IconButton(
                      tooltip: 'إعادة',
                      icon: const Icon(Icons.refresh_rounded, size: 28),
                      onPressed: _resetPractice,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButton<double>(
                  value: _speed,
                  items: const [
                    DropdownMenuItem(value: 0.75, child: Text('السرعة 0.75x')),
                    DropdownMenuItem(value: 1.0, child: Text('السرعة 1.0x')),
                    DropdownMenuItem(value: 1.25, child: Text('السرعة 1.25x')),
                    DropdownMenuItem(value: 1.5, child: Text('السرعة 1.5x')),
                  ],
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() => _speed = v);
                    await _audio.player.setSpeed(v);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // عدد التكرار + خيارات التكرار والإخفاء ووضع اختبار الحفظ
          Container(
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'عدد التكرار',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [1, 3, 5, 10].map((n) {
                    return ChoiceChip(
                      label: Text('${n}x'),
                      selected: _repeatTarget == n,
                      selectedColor: AppTheme.gold,
                      onSelected: (_) => setState(() => _repeatTarget = n),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تكرار الآية'),
                  value: _repeatAyah,
                  activeColor: AppTheme.gold,
                  onChanged: (v) => setState(() => _repeatAyah = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تكرار السورة'),
                  value: _repeatSurah,
                  activeColor: AppTheme.gold,
                  onChanged: (v) => setState(() => _repeatSurah = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('إخفاء الآية'),
                  value: _hideAyah,
                  activeColor: AppTheme.gold,
                  onChanged: (v) => setState(() {
                    _hideAyah = v;
                    _revealedInTest = false;
                  }),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('وضع اختبار الحفظ'),
                  subtitle: const Text('إخفاء النص وتسميع الآية ثم تسجيل الحفظ'),
                  value: _memorizationTestMode,
                  activeColor: AppTheme.gold,
                  onChanged: (v) => setState(() {
                    _memorizationTestMode = v;
                    _revealedInTest = false;
                  }),
                ),
                if (_memorizationTestMode) ...[
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _markMemorizedInTest,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('تأكيد حفظ الآية والانتقال للتالية'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
