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
  const SurahViewPage({super.key, required this.surah, this.onSettingsChanged});
  @override
  State<SurahViewPage> createState() => _SurahViewPageState();
}

class _SurahViewPageState extends State<SurahViewPage> {
  final AudioService _audio = AudioService();
  bool _isDownloaded = false, _isDownloading = false, _repeatSurah = false;
  bool _repeatAyah = false, _hideAyahsForTest = false, _showAyahBar = false;
  String _downloadStatus = '';
  int _repeatCount = 1, _activeAyahNumber = 0;
  double _speed = 1.0;
  Ayah? _selectedAyah;

  @override
  void initState() {
    super.initState();
    if (widget.surah.ayahs.isNotEmpty) {
      _selectedAyah = widget.surah.ayahs.first;
      _activeAyahNumber = _selectedAyah!.number;
    }
    _checkDownloaded();
  }

  Reciter get _reciter => kReciters.firstWhere(
        (r) => r.code == StorageService.reciterCode,
        orElse: () => kReciters.first,
      );

  Future<void> _checkDownloaded() async {
    final ok = await _audio.isSurahDownloaded(_reciter.code, widget.surah.number);
    if (mounted) setState(() => _isDownloaded = ok);
  }

  Future<void> _downloadSurah() async {
    setState(() { _isDownloading = true; _downloadStatus = 'جاري التحميل...'; });
    try {
      await _audio.downloadSurah(_reciter.code, widget.surah.number);
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isDownloaded = true;
        _downloadStatus = 'متاح دون اتصال';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _isDownloading = false; _downloadStatus = 'تعذر التحميل: $e'; });
    }
  }

  Future<void> _playAudio({int? ayahNumber}) async {
    final target = ayahNumber ?? _selectedAyah?.number ?? 1;
    final player = _audio.player;
    if (player.playing && _activeAyahNumber == target) {
      await player.pause();
      if (mounted) setState(() {});
      return;
    }
    setState(() => _activeAyahNumber = target);
    try {
      final loops = _repeatAyah ? _repeatCount : 1;
      for (int i = 0; i < loops; i++) {
        await _audio.playSurah(
          reciterCode: _reciter.code,
          surahNumber: widget.surah.number,
          speed: _speed,
          loopSurah: _repeatSurah,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر التشغيل: $e')),
      );
    }
    if (mounted) setState(() {});
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final memorized = StorageService.memorizedAyahs.toSet();
    final sel = _selectedAyah;

    return Scaffold(
      body: Column(
        children: [
          IslamicCurvedHeader(
            title: widget.surah.name,
            subtitle: '${widget.surah.ayahs.length} آية • ${_reciter.name}',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.repeat, color: AppTheme.lightGold),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RepeatPracticePage(
                        surah: widget.surah,
                        initialIndex: sel == null
                            ? 0
                            : widget.surah.ayahs
                                .indexWhere((a) => a.number == sel.number)
                                .clamp(0, widget.surah.ayahs.length - 1),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _hideAyahsForTest ? Icons.visibility_off : Icons.visibility,
                    color: AppTheme.lightGold,
                  ),
                  onPressed: () => setState(() => _hideAyahsForTest = !_hideAyahsForTest),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppTheme.primaryGreen,
                            child: IconButton(
                              icon: StreamBuilder<PlayerState>(
                                stream: _audio.player.playerStateStream,
                                builder: (_, s) => Icon(
                                  (s.data?.playing ?? false) ? Icons.pause : Icons.play_arrow,
                                  color: AppTheme.lightGold,
                                ),
                              ),
                              onPressed: () => _playAudio(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: StreamBuilder<Duration>(
                              stream: _audio.player.positionStream,
                              builder: (_, s) {
                                final pos = s.data ?? Duration.zero;
                                final dur = _audio.player.duration ?? Duration.zero;
                                final max = dur.inMilliseconds > 0 ? dur.inMilliseconds.toDouble() : 1.0;
                                return Column(
                                  children: [
                                    Slider(
                                      activeColor: AppTheme.gold,
                                      value: dur.inMilliseconds > 0 ? pos.inMilliseconds.clamp(0, dur.inMilliseconds).toDouble() : 0,
                                      max: max,
                                      onChanged: (v) => _audio.player.seek(Duration(milliseconds: v.round())),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [Text(_fmt(pos)), Text(_fmt(dur))],
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _isDownloading ? null : _downloadSurah,
                            icon: Icon(_isDownloaded ? Icons.offline_pin : Icons.download, color: AppTheme.gold),
                            label: Text(_isDownloaded ? 'محمّلة' : 'تحميل'),
                          ),
                        ],
                      ),
                      if (_downloadStatus.isNotEmpty)
                        Text(_downloadStatus, style: const TextStyle(fontSize: 11, color: AppTheme.gold)),
                      const GoldOrnamentDivider(),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final n in [1, 3, 5, 10])
                            ChoiceChip(
                              label: Text('${n}x'),
                              selected: _repeatCount == n,
                              selectedColor: AppTheme.gold,
                              onSelected: (_) => setState(() => _repeatCount = n),
                            ),
                          FilterChip(
                            label: const Text('آية'),
                            selected: _repeatAyah,
                            onSelected: (v) => setState(() => _repeatAyah = v),
                          ),
                          FilterChip(
                            label: const Text('سورة'),
                            selected: _repeatSurah,
                            onSelected: (v) => setState(() => _repeatSurah = v),
                          ),
                          DropdownButton<double>(
                            value: _speed,
                            items: const [
                              DropdownMenuItem(value: 0.75, child: Text('0.75x')),
                              DropdownMenuItem(value: 1.0, child: Text('1.0x')),
                              DropdownMenuItem(value: 1.25, child: Text('1.25x')),
                            ],
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _speed = v);
                              _audio.player.setSpeed(v);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.ornateFrame(isDark: isDark).copyWith(
                    border: Border.all(color: AppTheme.gold, width: 1.6),
                  ),
                  child: RichText(
                    textAlign: TextAlign.justify,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: StorageService.fontSize,
                        height: 2.0,
                        color: isDark ? Colors.white : const Color(0xFF16241E),
                      ),
                      children: widget.surah.ayahs.map((ayah) {
                        final isSel = sel?.number == ayah.number;
                        final isMem = memorized.contains('${widget.surah.number}:${ayah.number}');
                        return TextSpan(
                          text: _hideAyahsForTest ? '••••• ﴿${ayah.number}﴾ ' : '${ayah.text} ﴿${ayah.number}﴾ ',
                          style: TextStyle(
                            backgroundColor: isSel
                                ? AppTheme.gold.withValues(alpha: 0.25)
                                : (isMem ? AppTheme.primaryGreen.withValues(alpha: 0.14) : null),
                            color: isSel ? AppTheme.primaryGreen : null,
                            fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: widget.surah.ayahs.map((ayah) {
                    return ChoiceChip(
                      label: Text('${ayah.number}'),
                      selected: sel?.number == ayah.number,
                      selectedColor: AppTheme.gold,
                      onSelected: (_) => setState(() { _selectedAyah = ayah; _showAyahBar = true; }),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          if (_showAyahBar && sel != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: AppTheme.emeraldCardDecoration,
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton.icon(
                      onPressed: () => _playAudio(ayahNumber: sel.number),
                      icon: const Icon(Icons.play_arrow, color: AppTheme.lightGold),
                      label: Text('تلاوة ${sel.number}', style: const TextStyle(color: Colors.white)),
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TafsirTranslationPage(
                            surah: widget.surah,
                            initialAyah: sel,
                            onSettingsChanged: widget.onSettingsChanged,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.menu_book, color: AppTheme.lightGold),
                      label: const Text('التفسير', style: const TextStyle(color: Colors.white)),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await StorageService.toggleMemorized(widget.surah.number, sel.number);
                        if (mounted) setState(() {});
                      },
                      icon: const Icon(Icons.bookmark_add, color: AppTheme.lightGold),
                      label: const Text('حفظ', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
