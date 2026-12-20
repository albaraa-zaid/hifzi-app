import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'tafsir_translation_page.dart';

class MushafPage extends StatefulWidget {
  final List<Surah> surahs;
  final int initialSurahNumber;
  final bool isDark;
  final double fontSize;
  final String reciterId;
  final VoidCallback onProgressChanged;

  const MushafPage({
    super.key,
    required this.surahs,
    required this.initialSurahNumber,
    required this.isDark,
    required this.fontSize,
    required this.reciterId,
    required this.onProgressChanged,
  });

  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  late int _surahNumber;
  int _selectedAyah = 1;
  bool _isPlaying = false;
  bool _isDownloading = false;
  double _downloadProgress = 0;
  bool _isDownloaded = false;
  String? _statusMessage;
  bool _isError = false;
  Set<String> _savedKeys = const {};

  @override
  void initState() {
    super.initState();
    _surahNumber = widget.initialSurahNumber.clamp(1, 114);
    _loadMeta();
  }

  Surah get _currentSurah {
    return widget.surahs.firstWhere(
      (s) => s.number == _surahNumber,
      orElse: () => widget.surahs.first,
    );
  }

  Future<void> _loadMeta() async {
    final saved = await StorageService.getSavedAyahKeys();
    final downloaded =
        await AudioService.instance.isSurahDownloaded(widget.reciterId, _surahNumber);
    if (!mounted) return;
    setState(() {
      _savedKeys = saved;
      _isDownloaded = downloaded;
    });
  }

  Future<void> _selectSurah(int number) async {
    await AudioService.instance.stop();
    if (!mounted) return;
    setState(() {
      _surahNumber = number.clamp(1, 114);
      _selectedAyah = 1;
      _isPlaying = false;
      _statusMessage = null;
      _isError = false;
    });
    await StorageService.setLastPosition(_surahNumber, 1);
    await _loadMeta();
  }

  Future<void> _togglePlaySurah() async {
    setState(() {
      _statusMessage = null;
      _isError = false;
    });

    if (_isPlaying) {
      await AudioService.instance.pause();
      if (mounted) setState(() => _isPlaying = false);
      return;
    }

    setState(() => _isPlaying = true);
    try {
      await AudioService.instance.playSurah(
        reciterId: widget.reciterId,
        surahNumber: _surahNumber,
      );
      widget.onProgressChanged();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _isError = true;
        _statusMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _downloadSurah() async {
    if (_isDownloading) return;
    setState(() {
      _isDownloading = true;
      _downloadProgress = 0;
      _statusMessage = null;
      _isError = false;
    });

    try {
      await AudioService.instance.downloadSurah(
        reciterId: widget.reciterId,
        surahNumber: _surahNumber,
        onProgress: (p) {
          if (mounted) setState(() => _downloadProgress = p);
        },
      );
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isDownloaded = true;
        _statusMessage = 'تم تنزيل السورة للاستماع دون اتصال.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isError = true;
        _statusMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final surah = _currentSurah;
    final reciter = AudioService.reciterById(widget.reciterId);
    final frameBg = widget.isDark ? AppTheme.cardDark : const Color(0xFFFAF8F2);
    final textColor = widget.isDark ? AppTheme.inkDark : AppTheme.inkLight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 96),
        children: [
          // شريط اختيار السورة ومعلوماتها
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: widget.isDark ? AppTheme.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.gold.withValues(alpha: 0.45)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _surahNumber,
                      isExpanded: true,
                      items: widget.surahs
                          .map(
                            (s) => DropdownMenuItem<int>(
                              value: s.number,
                              child: Text(
                                '${s.number}. ${s.name} (${s.ayahs.length} آية)',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) _selectSurah(v);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'التفسير والترجمة',
                  icon: const Icon(Icons.translate_rounded, color: AppTheme.emerald),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TafsirTranslationPage(
                          surah: surah,
                          initialAyah: _selectedAyah,
                          reciterId: widget.reciterId,
                          isDark: widget.isDark,
                          fontSize: widget.fontSize,
                          onChanged: () {
                            _loadMeta();
                            widget.onProgressChanged();
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // شريط التشغيل والتحميل
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.isDark ? AppTheme.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.gold.withValues(alpha: 0.35)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.emerald,
                      child: IconButton(
                        icon: Icon(
                          _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Colors.white,
                        ),
                        onPressed: _togglePlaySurah,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reciter.name,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            _isDownloaded
                                ? 'متاح محلياً دون اتصال'
                                : 'تشغيل مباشر عبر البدائل الصوتية',
                            style: TextStyle(
                              color: textColor.withValues(alpha: 0.65),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isDownloading)
                      SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          value: _downloadProgress > 0 ? _downloadProgress : null,
                          strokeWidth: 2.5,
                          color: AppTheme.gold,
                        ),
                      )
                    else
                      TextButton.icon(
                        onPressed: _downloadSurah,
                        icon: Icon(
                          _isDownloaded
                              ? Icons.check_circle_rounded
                              : Icons.download_rounded,
                          color: _isDownloaded ? Colors.green : AppTheme.gold,
                          size: 18,
                        ),
                        label: Text(
                          _isDownloaded ? 'محمّل' : 'تحميل',
                          style: TextStyle(color: textColor, fontSize: 12),
                        ),
                      ),
                  ],
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (_isError ? Colors.red : Colors.green)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _statusMessage!,
                      style: TextStyle(
                        color: _isError ? Colors.redAccent : Colors.green.shade800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // إطار المصحف الذهبي
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: frameBg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.gold, width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.gold.withValues(alpha: 0.14),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Column(
              children: [
                // رأس السورة المزخرف
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.emeraldDark, AppTheme.emerald],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.gold, width: 1.2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        surah.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${surah.revelationType} • ${surah.ayahs.length} آية',
                        style: const TextStyle(color: AppTheme.gold, fontSize: 12),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // نص الآيات المتصل مع دائرة رقم الآية وتمييز المحفوظ
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  textDirection: TextDirection.rtl,
                  spacing: 4,
                  runSpacing: 8,
                  children: surah.ayahs.map((ayah) {
                    final isSelected = ayah.number == _selectedAyah;
                    final isSaved = _savedKeys.contains('${surah.number}:${ayah.number}');

                    return GestureDetector(
                      onTap: () async {
                        setState(() => _selectedAyah = ayah.number);
                        await StorageService.setLastPosition(surah.number, ayah.number);
                      },
                      onLongPress: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TafsirTranslationPage(
                              surah: surah,
                              initialAyah: ayah.number,
                              reciterId: widget.reciterId,
                              isDark: widget.isDark,
                              fontSize: widget.fontSize,
                              onChanged: () {
                                _loadMeta();
                                widget.onProgressChanged();
                              },
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.gold.withValues(alpha: 0.25)
                              : isSaved
                                  ? AppTheme.emerald.withValues(alpha: 0.10)
                                  : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: RichText(
                          textDirection: TextDirection.rtl,
                          text: TextSpan(
                            style: TextStyle(
                              color: textColor,
                              fontSize: widget.fontSize,
                              height: 1.9,
                              fontFamily: 'Amiri',
                            ),
                            children: [
                              TextSpan(text: '${ayah.text} '),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSaved ? AppTheme.emerald : AppTheme.gold,
                                      width: 1.3,
                                    ),
                                  ),
                                  child: Text(
                                    '${ayah.number}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isSaved ? AppTheme.emerald : AppTheme.gold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
