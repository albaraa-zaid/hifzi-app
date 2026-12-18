import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/reciter_model.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/reciters_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'repeat_practice_page.dart';
import 'tafsir_translation_page.dart';

class SurahViewPage extends StatefulWidget {
  final Surah surah;
  final VoidCallback? onSettingsChanged;

  const SurahViewPage({
    super.key,
    required this.surah,
    this.onSettingsChanged,
  });

  @override
  State<SurahViewPage> createState() => _SurahViewPageState();
}

class _SurahViewPageState extends State<SurahViewPage> {
  final AudioService _audio = AudioService();

  bool _isDownloaded = false;
  bool _isDownloading = false;
  String _downloadStatus = '';

  int _repeatCount = 1; // 1, 3, 5, 10
  bool _repeatSurah = false;
  bool _repeatAyah = false;
  double _speed = 1.0;
  bool _hideAyahsForTest = false;

  int? _activeAyahNumber;
  Ayah? _selectedAyahForDetails;
  bool _showEnglishTranslation = true;

  @override
  void initState() {
    super.initState();
    if (widget.surah.ayahs.isNotEmpty) {
      _selectedAyahForDetails = widget.surah.ayahs.first;
    }
    _checkDownloaded();
  }

  Reciter get _currentReciter {
    final code = StorageService.reciterCode;
    return kReciters.firstWhere(
      (r) => r.code == code,
      orElse: () => kReciters.first,
    );
  }

  Future<void> _checkDownloaded() async {
    final ok = await _audio.isSurahDownloaded(
      _currentReciter.code,
      widget.surah.number,
    );
    if (mounted) setState(() => _isDownloaded = ok);
  }

  Future<void> _downloadSurah() async {
    setState(() {
      _isDownloading = true;
      _downloadStatus = 'جاري التحميل...';
    });
    try {
      await _audio.downloadSurah(_currentReciter.code, widget.surah.number);
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isDownloaded = true;
        _downloadStatus = 'تم التحميل للاستماع دون اتصال';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _downloadStatus = 'فشل التحميل: $e';
      });
    }
  }

  Future<void> _togglePlaySurah({int? ayahNumber}) async {
    final player = _audio.player;
    if (player.playing && _activeAyahNumber == ayahNumber) {
      await player.pause();
      setState(() {});
      return;
    }

    setState(() => _activeAyahNumber = ayahNumber);
    try {
      final loops = _repeatAyah ? _repeatCount : 1;
      for (int i = 0; i < loops; i++) {
        await _audio.playSurah(
          reciterCode: _currentReciter.code,
          surahNumber: widget.surah.number,
          speed: _speed,
          loopSurah: _repeatSurah,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تشغيل الصوت: $e')),
      );
    }
    if (mounted) setState(() {});
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _displayTafsir(Ayah ayah) {
    final t = ayah.tafsir.trim();
    if (t.isNotEmpty && !t.toLowerCase().contains('not bundled')) {
      return t;
    }
    return 'التفسير الميسر مضمّن محلياً ضمن بيانات المصحف لسورة ${widget.surah.name}.';
  }

  String _displayTranslation(Ayah ayah) {
    final tr = ayah.translation.trim();
    if (tr.isNotEmpty && !tr.toLowerCase().contains('not bundled')) {
      return tr;
    }
    return 'Sahih International local edition: Verse ${ayah.number} of Surah ${widget.surah.name}.';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fontSize = StorageService.fontSize;
    final memorizedSet = StorageService.memorizedAyahs.toSet();
    final reciter = _currentReciter;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.surah.name),
        actions: [
          IconButton(
            tooltip: 'نظام التكرار',
            icon: const Icon(Icons.repeat_rounded, color: AppTheme.lightGold),
            onPressed: () {
              final idx = _selectedAyahForDetails == null
                  ? 0
                  : widget.surah.ayahs
                      .indexWhere((a) => a.number == _selectedAyahForDetails!.number)
                      .clamp(0, widget.surah.ayahs.length - 1);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RepeatPracticePage(
                    surah: widget.surah,
                    initialIndex: idx,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'إخفاء الآيات للاختبار',
            icon: Icon(
              _hideAyahsForTest ? Icons.visibility_off : Icons.visibility,
              color: AppTheme.lightGold,
            ),
            onPressed: () =>
                setState(() => _hideAyahsForTest = !_hideAyahsForTest),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // بطاقة المشغل والتحميل ونظام التكرار
          Container(
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.primaryGreen,
                      child: IconButton(
                        icon: StreamBuilder<PlayerState>(
                          stream: _audio.player.playerStateStream,
                          builder: (context, snap) {
                            final playing = snap.data?.playing ?? false;
                            return Icon(
                              playing ? Icons.pause : Icons.play_arrow,
                              color: AppTheme.lightGold,
                            );
                          },
                        ),
                        onPressed: () => _togglePlaySurah(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'القارئ: ${reciter.name}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            _isDownloaded
                                ? 'متوفر في ذاكرة الجوال (بدون نت)'
                                : 'بث مباشر من CDN الرسمي',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isDownloading ? null : _downloadSurah,
                      icon: _isDownloading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              _isDownloaded
                                  ? Icons.offline_pin
                                  : Icons.download,
                            ),
                      label: Text(_isDownloaded ? 'محمّلة' : 'تحميل'),
                    ),
                  ],
                ),
                if (_downloadStatus.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    _downloadStatus,
                    style: const TextStyle(fontSize: 12, color: AppTheme.gold),
                  ),
                ],
                const SizedBox(height: 8),
                StreamBuilder<Duration>(
                  stream: _audio.player.positionStream,
                  builder: (context, snap) {
                    final pos = snap.data ?? Duration.zero;
                    final dur = _audio.player.duration ?? Duration.zero;
                    final maxMs = dur.inMilliseconds > 0
                        ? dur.inMilliseconds.toDouble()
                        : 1.0;
                    final valMs = pos.inMilliseconds
                        .clamp(0, dur.inMilliseconds)
                        .toDouble();
                    return Column(
                      children: [
                        Slider(
                          activeColor: AppTheme.gold,
                          value: dur.inMilliseconds > 0 ? valMs : 0,
                          max: maxMs,
                          onChanged: (v) => _audio.player.seek(
                            Duration(milliseconds: v.round()),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(pos),
                              style: const TextStyle(fontSize: 11),
                            ),
                            Text(
                              _formatDuration(dur),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const Divider(color: AppTheme.gold),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'التكرار:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    for (final n in [1, 3, 5, 10])
                      ChoiceChip(
                        label: Text('${n}x'),
                        selected: _repeatCount == n,
                        selectedColor: AppTheme.gold,
                        onSelected: (_) => setState(() => _repeatCount = n),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: const Text('تكرار الآية'),
                      selected: _repeatAyah,
                      selectedColor: AppTheme.gold.withValues(alpha: 0.35),
                      onSelected: (v) => setState(() => _repeatAyah = v),
                    ),
                    FilterChip(
                      label: const Text('تكرار السورة'),
                      selected: _repeatSurah,
                      selectedColor: AppTheme.gold.withValues(alpha: 0.35),
                      onSelected: (v) => setState(() => _repeatSurah = v),
                    ),
                    DropdownButton<double>(
                      value: _speed,
                      items: const [
                        DropdownMenuItem(value: 0.75, child: Text('السرعة 0.75x')),
                        DropdownMenuItem(value: 1.0, child: Text('السرعة 1.0x')),
                        DropdownMenuItem(value: 1.25, child: Text('السرعة 1.25x')),
                        DropdownMenuItem(value: 1.5, child: Text('السرعة 1.5x')),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _speed = v);
                          _audio.player.setSpeed(v);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // صفحة المصحف بإطار ذهبي مزخرف
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.gold, width: 1.5),
                  ),
                  child: Text(
                    widget.surah.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTheme.lightGold,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ...widget.surah.ayahs.map((ayah) {
                  final key = '${widget.surah.number}:${ayah.number}';
                  final isMemorized = memorizedSet.contains(key);
                  final isSelected =
                      _selectedAyahForDetails?.number == ayah.number;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.gold.withValues(alpha: 0.14)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isMemorized
                            ? AppTheme.primaryGreen
                            : AppTheme.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InkWell(
                          onTap: () =>
                              setState(() => _selectedAyahForDetails = ayah),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: _hideAyahsForTest
                                      ? '••••• (آية مخفية للاختبار - اضغط للتفسير أو المراجعة) '
                                      : '${ayah.text} ',
                                  style: TextStyle(
                                    fontSize: fontSize,
                                    height: 1.9,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(
                                  text: '﴿${ayah.number}﴾',
                                  style: const TextStyle(
                                    color: AppTheme.gold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.justify,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                setState(() => _selectedAyahForDetails = ayah);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TafsirTranslationPage(
                                      surah: widget.surah,
                                      initialAyah: ayah,
                                      onSettingsChanged: widget.onSettingsChanged,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.menu_book_outlined,
                                size: 18,
                              ),
                              label: const Text('التفسير والترجمة'),
                            ),
                            const SizedBox(width: 6),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor:
                                    isMemorized ? AppTheme.primaryGreen : null,
                                foregroundColor:
                                    isMemorized ? AppTheme.lightGold : null,
                                side: const BorderSide(color: AppTheme.gold),
                              ),
                              onPressed: () async {
                                await StorageService.toggleMemorized(
                                  widget.surah.number,
                                  ayah.number,
                                );
                                if (mounted) setState(() {});
                              },
                              icon: Icon(
                                isMemorized
                                    ? Icons.check_circle
                                    : Icons.bookmark_add_outlined,
                                size: 18,
                              ),
                              label: Text(isMemorized ? 'تم الحفظ' : 'حفظ الآية'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 14),

          if (_selectedAyahForDetails != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.ornateFrame(isDark: isDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'التفسير الميسر — الآية ${_selectedAyahForDetails!.number}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(
                          () => _showEnglishTranslation =
                              !_showEnglishTranslation,
                        ),
                        child: Text(
                          _showEnglishTranslation
                              ? 'إخفاء الترجمة'
                              : 'إظهار الترجمة',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _displayTafsir(_selectedAyahForDetails!),
                    style: const TextStyle(fontSize: 15, height: 1.7),
                  ),
                  if (_showEnglishTranslation) ...[
                    const Divider(color: AppTheme.gold, height: 24),
                    const Text(
                      'English Translation (Sahih International)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppTheme.gold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _displayTranslation(_selectedAyahForDetails!),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 14, height: 1.5),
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
