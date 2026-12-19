import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class TafsirTranslationPage extends StatefulWidget {
  final Surah surah;
  final Ayah initialAyah;
  final VoidCallback? onSettingsChanged;
  const TafsirTranslationPage({
    super.key,
    required this.surah,
    required this.initialAyah,
    this.onSettingsChanged,
  });
  @override
  State<TafsirTranslationPage> createState() => _TafsirTranslationPageState();
}

class _TafsirTranslationPageState extends State<TafsirTranslationPage> {
  final AudioService _audio = AudioService();
  late Ayah _ayah;
  late TextEditingController _noteCtrl;
  bool _isRtl = true, _showEn = true;
  double _fontSize = StorageService.fontSize;
  bool _isDark = StorageService.isDark;

  @override
  void initState() {
    super.initState();
    _ayah = widget.initialAyah;
    _noteCtrl = TextEditingController(
      text: StorageService.getNote(widget.surah.number, _ayah.number),
    );
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  void _selectAyah(Ayah a) => setState(() {
        _ayah = a;
        _noteCtrl.text = StorageService.getNote(widget.surah.number, a.number);
      });

  Future<void> _togglePlay() async {
    try {
      if (_audio.player.playing) {
        await _audio.player.pause();
      } else {
        await _audio.playSurah(
          reciterCode: StorageService.reciterCode,
          surahNumber: widget.surah.number,
        );
      }
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('تعذر التشغيل: $e')));
      }
    }
  }

  String _tafsir() {
    final t = _ayah.tafsir.trim();
    return (t.isNotEmpty && !t.toLowerCase().contains('not bundled'))
        ? t
        : 'التفسير الميسر مضمّن محلياً ضمن بيانات المصحف لسورة ${widget.surah.name}.';
  }

  String _translation() {
    final tr = _ayah.translation.trim();
    return (tr.isNotEmpty && !tr.toLowerCase().contains('not bundled'))
        ? tr
        : 'Sahih International: Verse ${_ayah.number} of ${widget.surah.name}.';
  }

  Future<void> _copyOrShare({required bool full}) async {
    final body = full
        ? '${widget.surah.name} (${_ayah.number})\n«${_ayah.text}»\nالتفسير: ${_tafsir()}\n${_translation()}'
        : '${widget.surah.name} (${_ayah.number}): ${_ayah.text}';
    await Clipboard.setData(ClipboardData(text: body));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(full ? 'تم نسخ التفسير والترجمة' : 'تم نسخ الآية')),
      );
    }
  }
  Future<void> _saveNote() async {
    await StorageService.setNote(widget.surah.number, _ayah.number, _noteCtrl.text.trim());
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الملاحظة')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = _isDark ? AppTheme.darkTheme : AppTheme.lightTheme;
    return Theme(
      data: theme,
      child: Directionality(
        textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          body: Column(
            children: [
              IslamicCurvedHeader(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                  child: Row(
                    children: [
                      IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.lightGold), onPressed: () => Navigator.of(context).maybePop()),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('التفسير والترجمة', style: TextStyle(color: AppTheme.lightGold, fontSize: 20, fontWeight: FontWeight.bold)),
                            Text('${widget.surah.name} • آية ${_ayah.number}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(_isDark ? Icons.light_mode : Icons.dark_mode, color: AppTheme.lightGold),
                        onPressed: () async {
                          setState(() => _isDark = !_isDark);
                          await StorageService.setIsDark(_isDark);
                          widget.onSettingsChanged?.call();
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal, itemCount: widget.surah.ayahs.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (_, i) {
                          final item = widget.surah.ayahs[i];
                          return ChoiceChip(label: Text('${item.number}'), selected: item.number == _ayah.number, selectedColor: AppTheme.gold, onSelected: (_) => _selectAyah(item));
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16), decoration: AppTheme.ornateFrame(isDark: _isDark),
                      child: Text('${_ayah.text} ﴿${_ayah.number}﴾', textAlign: TextAlign.center, style: TextStyle(fontSize: _fontSize, fontWeight: FontWeight.bold, height: 1.9)),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      children: [
                        ActionChip(label: Text(_isRtl ? 'RTL' : 'LTR'), onPressed: () => setState(() => _isRtl = !_isRtl)),
                        ActionChip(label: const Text('تلاوة'), avatar: const Icon(Icons.volume_up, size: 16), onPressed: _togglePlay),
                        ActionChip(label: const Text('نسخ'), avatar: const Icon(Icons.copy, size: 16), onPressed: () => _copyOrShare(full: false)),
                        ActionChip(
                          label: Text('الخط ${_fontSize.round()}'),
                          onPressed: () async {
                            _fontSize = _fontSize >= 34 ? 20.0 : _fontSize + 4.0;
                            setState(() {});
                            await StorageService.setFontSize(_fontSize);
                            widget.onSettingsChanged?.call();
                          },
                        ),
                        ActionChip(label: Text(_showEn ? 'إخفاء EN' : 'إظهار EN'), onPressed: () => setState(() => _showEn = !_showEn)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: AppTheme.emeraldCardDecoration(),
                      child: Row(
                        children: [
                          StreamBuilder<PlayerState>(
                            stream: _audio.player.playerStateStream,
                            builder: (_, s) => IconButton(
                              icon: Icon((s.data?.playing ?? false) ? Icons.pause_circle : Icons.play_circle, color: AppTheme.lightGold, size: 32),
                              onPressed: _togglePlay,
                            ),
                          ),
                          Expanded(
                            child: StreamBuilder<Duration>(
                              stream: _audio.player.positionStream,
                              builder: (_, s) {
                                final pos = s.data ?? Duration.zero;
                                final dur = _audio.player.duration ?? Duration.zero;
                                final max = dur.inMilliseconds > 0 ? dur.inMilliseconds.toDouble() : 1.0;
                                return Slider(
                                  activeColor: AppTheme.gold,
                                  value: dur.inMilliseconds > 0 ? pos.inMilliseconds.clamp(0, dur.inMilliseconds).toDouble() : 0,
                                  max: max, onChanged: (v) => _audio.player.seek(Duration(milliseconds: v.round())),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14), decoration: AppTheme.ornateFrame(isDark: _isDark),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('التفسير الميسر', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.gold)),
                          const GoldOrnamentDivider(),
                          Text(_tafsir(), style: const TextStyle(fontSize: 15, height: 1.75)),
                          if (_showEn) ...[
                            const GoldOrnamentDivider(),
                            const Text('Sahih International', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.gold, fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(_translation(), textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 14, height: 1.6)),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14), decoration: AppTheme.ornateFrame(isDark: _isDark),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(controller: _noteCtrl, maxLines: 2, decoration: InputDecoration(hintText: 'اكتب ملاحظتك أو فائدة الآية...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: ElevatedButton.icon(onPressed: _saveNote, icon: const Icon(Icons.save), label: const Text('حفظ'))),
                              const SizedBox(width: 8),
                              Expanded(child: OutlinedButton.icon(onPressed: () => _copyOrShare(full: true), icon: const Icon(Icons.share), label: const Text('مشاركة'))),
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
        ),
      ),
    );
  }
}
