import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class TafsirTranslationPage extends StatefulWidget {
  final Surah surah;
  final int initialAyah;
  final String reciterId;
  final bool isDark;
  final double fontSize;
  final VoidCallback onChanged;

  const TafsirTranslationPage({
    super.key,
    required this.surah,
    required this.initialAyah,
    required this.reciterId,
    required this.isDark,
    required this.fontSize,
    required this.onChanged,
  });

  @override
  State<TafsirTranslationPage> createState() => _TafsirTranslationPageState();
}

class _TafsirTranslationPageState extends State<TafsirTranslationPage> {
  late int _ayahNumber;
  late double _fontSize;
  bool _rtl = true;
  bool _hideEnglish = false;
  bool _isSaved = false;
  bool _isFavorite = false;
  bool _isPlaying = false;
  String? _audioError;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ayahNumber = widget.initialAyah.clamp(1, widget.surah.ayahs.length);
    _fontSize = widget.fontSize;
    _loadAyahState();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Ayah get _currentAyah {
    return widget.surah.ayahs.firstWhere(
      (a) => a.number == _ayahNumber,
      orElse: () => widget.surah.ayahs.first,
    );
  }

  Future<void> _loadAyahState() async {
    final saved = await StorageService.isAyahSaved(widget.surah.number, _ayahNumber);
    final favs = await StorageService.getFavorites();
    final note = await StorageService.getNote(widget.surah.number, _ayahNumber);
    if (!mounted) return;
    setState(() {
      _isSaved = saved;
      _isFavorite = favs.contains('${widget.surah.number}:$_ayahNumber');
      _noteCtrl.text = note;
    });
  }

  Future<void> _playAyah() async {
    setState(() => _audioError = null);
    if (_isPlaying) {
      await AudioService.instance.pause();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }
    setState(() => _isPlaying = true);
    try {
      await AudioService.instance.playAyah(
        reciterId: widget.reciterId,
        surahNumber: widget.surah.number,
        ayahNumber: _ayahNumber,
      );
      widget.onChanged();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _audioError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _toggleSaved() async {
    final nowSaved =
        await StorageService.toggleSavedAyah(widget.surah.number, _ayahNumber);
    if (!mounted) return;
    setState(() => _isSaved = nowSaved);
    widget.onChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nowSaved
              ? 'تمت إضافة الآية إلى محفوظاتك الحقيقية.'
              : 'تمت إزالة الآية من المحفوظات.',
        ),
      ),
    );
  }

  Future<void> _saveNoteAndFavorite() async {
    await StorageService.saveNote(widget.surah.number, _ayahNumber, _noteCtrl.text);
    widget.onChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الملاحظة.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ayah = _currentAyah;
    final cardBg = widget.isDark ? AppTheme.cardDark : Colors.white;
    final textColor = widget.isDark ? AppTheme.inkDark : AppTheme.inkLight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: widget.isDark ? AppTheme.emeraldDark : AppTheme.paper,
        appBar: AppBar(
          title: Text('التفسير والترجمة • ${widget.surah.name}'),
          actions: [
            IconButton(
              icon: Icon(
                _isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                color: AppTheme.gold,
              ),
              onPressed: () async {
                final added = await StorageService.toggleFavorite(
                  widget.surah.number,
                  _ayahNumber,
                );
                if (mounted) setState(() => _isFavorite = added);
                widget.onChanged();
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            // شريط أرقام الآيات الكامل للسورة
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.surah.ayahs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final num = widget.surah.ayahs[idx].number;
                  final active = num == _ayahNumber;
                  return ChoiceChip(
                    label: Text('$num'),
                    selected: active,
                    selectedColor: AppTheme.gold,
                    onSelected: (_) async {
                      await AudioService.instance.stop();
                      setState(() {
                        _ayahNumber = num;
                        _isPlaying = false;
                        _audioError = null;
                      });
                      await _loadAyahState();
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // بطاقة الآية
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.gold.withValues(alpha: 0.45)),
              ),
              child: Text(
                '${ayah.text} ﴿${ayah.number}﴾',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textColor,
                  fontSize: _fontSize,
                  height: 1.8,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // أزرار التحكم (Wrap بدون تزاحم)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.volume_up_rounded,
                    size: 18,
                  ),
                  label: Text(_isPlaying ? 'إيقاف' : 'تلاوة'),
                  onPressed: _playAyah,
                ),
                ActionChip(
                  avatar: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('نسخ'),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: ayah.text));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ الآية.')),
                    );
                  },
                ),
                ActionChip(
                  label: Text(_rtl ? 'RTL' : 'LTR'),
                  onPressed: () => setState(() => _rtl = !_rtl),
                ),
                ActionChip(
                  label: Text(_hideEnglish ? 'إظهار EN' : 'إخفاء EN'),
                  onPressed: () => setState(() => _hideEnglish = !_hideEnglish),
                ),
                ActionChip(
                  label: Text('الخط ${_fontSize.round()}'),
                  onPressed: () => setState(() {
                    _fontSize = _fontSize >= 34 ? 22 : _fontSize + 4;
                  }),
                ),
              ],
            ),

            if (_audioError != null) ...[
              const SizedBox(height: 8),
              Text(
                _audioError!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
            ],

            const SizedBox(height: 12),

            // التفسير الميسر الحقيقي
            _SectionCard(
              cardBg: cardBg,
              textColor: textColor,
              title: 'التفسير الميسر',
              subtitle: 'Tafsir Al-Muyassar',
              body: ayah.tafsir.isNotEmpty
                  ? ayah.tafsir
                  : 'لم يتوفر التفسير الميسر محلياً؛ تأكد من اتصال الإنترنت لإتمام المزامنة.',
              textDirection: TextDirection.rtl,
            ),

            if (!_hideEnglish) ...[
              const SizedBox(height: 12),
              _SectionCard(
                cardBg: cardBg,
                textColor: textColor,
                title: 'English Translation',
                subtitle: 'Sahih International',
                body: ayah.translation.isNotEmpty
                    ? ayah.translation
                    : 'English translation is not cached yet; connect to sync.',
                textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
              ),
            ],

            const SizedBox(height: 12),

            // الملاحظات وحفظ التقدم الحقيقي
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.gold.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _noteCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'اكتب ملاحظتك أو فائدة الآية...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _saveNoteAndFavorite,
                          child: const Text('حفظ الملاحظة'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                _isSaved ? Colors.green.shade700 : AppTheme.emerald,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _toggleSaved,
                          icon: Icon(
                            _isSaved
                                ? Icons.check_circle_rounded
                                : Icons.bookmark_add_rounded,
                          ),
                          label: Text(_isSaved ? 'محفوظة ✓' : 'تثبيت كمحفوظة'),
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
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Color cardBg;
  final Color textColor;
  final String title;
  final String subtitle;
  final String body;
  final TextDirection textDirection;

  const _SectionCard({
    required this.cardBg,
    required this.textColor,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.textDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.emerald,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.6),
              fontSize: 11,
            ),
          ),
          const Divider(height: 16),
          Directionality(
            textDirection: textDirection,
            child: Text(
              body,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
