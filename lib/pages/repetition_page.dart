import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class RepetitionPage extends StatefulWidget {
  final List<Surah> surahs;
  final int initialSurah;
  final String reciterId;
  final bool isDark;
  final double fontSize;
  final VoidCallback onProgressChanged;

  const RepetitionPage({
    super.key,
    required this.surahs,
    required this.initialSurah,
    required this.reciterId,
    required this.isDark,
    required this.fontSize,
    required this.onProgressChanged,
  });

  @override
  State<RepetitionPage> createState() => _RepetitionPageState();
}

class _RepetitionPageState extends State<RepetitionPage> {
  late int _surahNumber;
  int _ayahIndex = 0;
  int _repeatCount = 3;
  double _speed = 1.0;
  bool _loopVerse = true;
  bool _hideAyah = false;
  bool _isPlaying = false;
  bool _isSaved = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _surahNumber = widget.initialSurah.clamp(1, 114);
    _syncSavedState();
  }

  Surah get _surah {
    return widget.surahs.firstWhere(
      (s) => s.number == _surahNumber,
      orElse: () => widget.surahs.first,
    );
  }

  Ayah get _ayah => _surah.ayahs[_ayahIndex.clamp(0, _surah.ayahs.length - 1)];

  Future<void> _syncSavedState() async {
    final saved = await StorageService.isAyahSaved(_surah.number, _ayah.number);
    if (mounted) setState(() => _isSaved = saved);
  }

  Future<void> _togglePlay() async {
    setState(() => _status = null);
    if (_isPlaying) {
      await AudioService.instance.pause();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }

    setState(() => _isPlaying = true);
    try {
      await AudioService.instance.playAyah(
        reciterId: widget.reciterId,
        surahNumber: _surah.number,
        ayahNumber: _ayah.number,
        speed: _speed,
        repeatCount: _loopVerse ? _repeatCount : 1,
      );
      widget.onProgressChanged();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _status = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  Future<void> _markSaved() async {
    final nowSaved =
        await StorageService.toggleSavedAyah(_surah.number, _ayah.number);
    if (!mounted) return;
    setState(() => _isSaved = nowSaved);
    widget.onProgressChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nowSaved
              ? 'تم تثبيت الآية ${_ayah.number} في تقدمك الحقيقي.'
              : 'تمت إزالة الآية من المحفوظات.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = widget.isDark ? AppTheme.cardDark : Colors.white;
    final textColor = widget.isDark ? AppTheme.inkDark : AppTheme.inkLight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: widget.isDark ? AppTheme.emeraldDark : AppTheme.paper,
        appBar: AppBar(title: const Text('نظام التكرار')),
        body: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            // اختيار السورة والآية
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.gold.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButton<int>(
                      value: _surahNumber,
                      isExpanded: true,
                      items: widget.surahs
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.number,
                              child: Text(s.name, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) async {
                        if (v == null) return;
                        await AudioService.instance.stop();
                        setState(() {
                          _surahNumber = v;
                          _ayahIndex = 0;
                          _isPlaying = false;
                        });
                        await _syncSavedState();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  DropdownButton<int>(
                    value: _ayahIndex,
                    items: List.generate(
                      _surah.ayahs.length,
                      (i) => DropdownMenuItem(
                        value: i,
                        child: Text('آية ${i + 1}'),
                      ),
                    ),
                    onChanged: (v) async {
                      if (v == null) return;
                      await AudioService.instance.stop();
                      setState(() {
                        _ayahIndex = v;
                        _isPlaying = false;
                      });
                      await _syncSavedState();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // بطاقة الآية وإعدادات التشغيل
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.gold, width: 1.6),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Chip(
                        label: Text('الآية ${_ayah.number}'),
                        backgroundColor: AppTheme.gold.withValues(alpha: 0.2),
                      ),
                      Text(
                        'تكرار $_repeatCount×',
                        style: const TextStyle(
                          color: AppTheme.emerald,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? AppTheme.emeraldDark.withValues(alpha: 0.6)
                          : AppTheme.paper,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _hideAyah
                          ? 'الآية مخفية — اختبر حفظك غيباً ثم اضغط لإظهارها'
                          : _ayah.text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _hideAyah ? AppTheme.gold : textColor,
                        fontSize: _hideAyah ? 16 : widget.fontSize,
                        height: 1.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        iconSize: 34,
                        icon: const Icon(Icons.skip_next_rounded),
                        onPressed: _ayahIndex > 0
                            ? () async {
                                await AudioService.instance.stop();
                                setState(() {
                                  _ayahIndex--;
                                  _isPlaying = false;
                                });
                                await _syncSavedState();
                              }
                            : null,
                      ),
                      const SizedBox(width: 12),
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppTheme.emerald,
                        child: IconButton(
                          iconSize: 32,
                          icon: Icon(
                            _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: Colors.white,
                          ),
                          onPressed: _togglePlay,
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        iconSize: 34,
                        icon: const Icon(Icons.skip_previous_rounded),
                        onPressed: _ayahIndex < _surah.ayahs.length - 1
                            ? () async {
                                await AudioService.instance.stop();
                                setState(() {
                                  _ayahIndex++;
                                  _isPlaying = false;
                                });
                                await _syncSavedState();
                              }
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DropdownButton<double>(
                    value: _speed,
                    items: const [0.75, 1.0, 1.25, 1.5]
                        .map((s) => DropdownMenuItem(value: s, child: Text('السرعة ${s}x')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _speed = v);
                    },
                  ),
                  if (_status != null)
                    Text(
                      _status!,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // عدد مرات التكرار
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'عدد مرات التكرار',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [1, 3, 5, 10].map((n) {
                      final active = _repeatCount == n;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Center(child: Text('${n}x')),
                            selected: active,
                            selectedColor: AppTheme.emerald,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : textColor,
                              fontWeight: FontWeight.bold,
                            ),
                            onSelected: (_) => setState(() => _repeatCount = n),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  SwitchListTile(
                    title: const Text('تكرار الآية'),
                    subtitle: const Text('تُعاد الآية الحالية حسب العدد المحدد'),
                    value: _loopVerse,
                    onChanged: (v) => setState(() => _loopVerse = v),
                  ),
                  SwitchListTile(
                    title: const Text('إخفاء الآية'),
                    subtitle: const Text('لاختبار الحفظ والاستذكار'),
                    value: _hideAyah,
                    onChanged: (v) => setState(() => _hideAyah = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // تثبيت الحفظ الحقيقي
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isSaved ? Colors.green.shade700 : AppTheme.emerald,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _markSaved,
                icon: Icon(
                  _isSaved ? Icons.check_circle_rounded : Icons.bookmark_add_rounded,
                ),
                label: Text(
                  _isSaved
                      ? 'تم تثبيت الآية في تقدمك ✓'
                      : 'تثبيت كمحفوظة (زيادة التقدم الحقيقي)',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
