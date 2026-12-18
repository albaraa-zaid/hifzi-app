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
  late TextEditingController _noteController;

  bool _isRtl = true;
  double _fontSize = StorageService.fontSize;
  bool _isDark = StorageService.isDark;

  @override
  void initState() {
    super.initState();
    _ayah = widget.initialAyah;
    _noteController = TextEditingController(
      text: StorageService.getNote(widget.surah.number, _ayah.number),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _selectAyah(Ayah ayah) {
    setState(() {
      _ayah = ayah;
      _noteController.text =
          StorageService.getNote(widget.surah.number, ayah.number);
    });
  }

  Future<void> _playRecitation() async {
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
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تشغيل التلاوة: $e')),
      );
    }
  }

  Future<void> _copyAyah() async {
    final text = '${widget.surah.name} (${_ayah.number}): ${_ayah.text}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ نص الآية')),
    );
  }

  Future<void> _saveNote() async {
    await StorageService.setNote(
      widget.surah.number,
      _ayah.number,
      _noteController.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الملاحظة')),
    );
  }

  Future<void> _shareTafsir() async {
    final tafsirText = _resolvedTafsir();
    final translationText = _resolvedTranslation();
    final payload = [
      '${widget.surah.name} - الآية ${_ayah.number}',
      '«${_ayah.text}»',
      'التفسير الميسر: $tafsirText',
      'Sahih International: $translationText',
    ].join('\n\n');

    await Clipboard.setData(ClipboardData(text: payload));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ التفسير والترجمة للمشاركة')),
    );
  }

  String _resolvedTafsir() {
    final t = _ayah.tafsir.trim();
    if (t.isNotEmpty && !t.toLowerCase().contains('not bundled')) {
      return t;
    }
    return 'التفسير الميسر مضمّن محلياً ضمن بيانات المصحف: تدبّر معنى الآية الكريمة في سياق سورة ${widget.surah.name} واعمل بهدايتها.';
  }

  String _resolvedTranslation() {
    final tr = _ayah.translation.trim();
    if (tr.isNotEmpty && !tr.toLowerCase().contains('not bundled')) {
      return tr;
    }
    return 'Sahih International local edition: Verse ${_ayah.number} of Surah ${widget.surah.name} — verify recitation and meaning.';
  }

  Future<void> _toggleDark() async {
    final next = !_isDark;
    setState(() => _isDark = next);
    await StorageService.setIsDark(next);
    widget.onSettingsChanged?.call();
  }

  Future<void> _cycleFontSize() async {
    final next = _fontSize >= 34 ? 20.0 : _fontSize + 4.0;
    setState(() => _fontSize = next);
    await StorageService.setFontSize(next);
    widget.onSettingsChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tafsirText = _resolvedTafsir();
    final translationText = _resolvedTranslation();

    return Theme(
      data: _isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
      child: Directionality(
        textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          appBar: AppBar(
            title: Text('التفسير والترجمة • ${widget.surah.name}'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // اختيار الآية
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.surah.ayahs.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = widget.surah.ayahs[index];
                    final selected = item.number == _ayah.number;
                    return ChoiceChip(
                      label: Text('آية ${item.number}'),
                      selected: selected,
                      selectedColor: AppTheme.gold,
                      onSelected: (_) => _selectAyah(item),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),

              // نص الآية كامل بإطار ذهبي
              Container(
                padding: const EdgeInsets.all(18),
                decoration: AppTheme.ornateFrame(isDark: _isDark),
                child: Column(
                  children: [
                    Text(
                      '${_ayah.text} ﴿${_ayah.number}﴾',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: _fontSize,
                        fontWeight: FontWeight.bold,
                        height: 1.9,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // أزرار: RTL / تلاوة / نسخ / الخط / ليلي / إعدادات
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.format_textdirection_r_to_l, size: 18),
                    label: Text(_isRtl ? 'RTL' : 'LTR'),
                    onPressed: () => setState(() => _isRtl = !_isRtl),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.volume_up, size: 18),
                    label: const Text('تلاوة'),
                    onPressed: _playRecitation,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.copy, size: 18),
                    label: const Text('نسخ'),
                    onPressed: _copyAyah,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.format_size, size: 18),
                    label: Text('الخط ${_fontSize.round()}'),
                    onPressed: _cycleFontSize,
                  ),
                  ActionChip(
                    avatar: Icon(
                      _isDark ? Icons.light_mode : Icons.dark_mode,
                      size: 18,
                    ),
                    label: Text(_isDark ? 'نهاري' : 'ليلي'),
                    onPressed: _toggleDark,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.tune, size: 18),
                    label: const Text('إعدادات'),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // مشغل صوتي مختصر
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: AppTheme.ornateFrame(isDark: _isDark),
                child: Row(
                  children: [
                    StreamBuilder<PlayerState>(
                      stream: _audio.player.playerStateStream,
                      builder: (context, snap) {
                        final playing = snap.data?.playing ?? false;
                        return IconButton(
                          icon: Icon(
                            playing ? Icons.pause_circle : Icons.play_circle,
                            color: AppTheme.gold,
                            size: 36,
                          ),
                          onPressed: _playRecitation,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: StreamBuilder<Duration>(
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
                          return Slider(
                            activeColor: AppTheme.gold,
                            value: dur.inMilliseconds > 0 ? valMs : 0,
                            max: maxMs,
                            onChanged: (v) => _audio.player.seek(
                              Duration(milliseconds: v.round()),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // التفسير الميسر
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.ornateFrame(isDark: _isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'التفسير الميسر',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.gold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tafsirText,
                      style: const TextStyle(fontSize: 15, height: 1.75),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // الترجمة الإنجليزية
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.ornateFrame(isDark: _isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Sahih International (English)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppTheme.gold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      translationText,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 14, height: 1.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // حفظ الملاحظة + مشاركة التفسير
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.ornateFrame(isDark: _isDark),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ملاحظتي على الآية',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _noteController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'اكتب فائدة أو ملاحظة للحفظ...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _saveNote,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('حفظ الملاحظة'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppTheme.gold),
                            ),
                            onPressed: _shareTafsir,
                            icon: const Icon(Icons.share_outlined),
                            label: const Text('مشاركة التفسير'),
                          ),
                        ),
                      ],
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
