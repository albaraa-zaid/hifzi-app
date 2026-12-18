import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/reciter_model.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/quran_service.dart';
import '../services/reciters_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class AudioPlayerPage extends StatefulWidget {
  final Surah? initialSurah;
  const AudioPlayerPage({super.key, this.initialSurah});

  @override
  State<AudioPlayerPage> createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  final AudioService _audio = AudioService();

  List<Surah> _surahs = [];
  Surah? _selectedSurah;
  Reciter _selectedReciter = kReciters.first;

  bool _isDownloaded = false;
  bool _isDownloading = false;
  bool _shuffle = false;
  bool _loop = false;
  String _statusMessage = '';
  DateTime? _playStartTime;

  @override
  void initState() {
    super.initState();
    _selectedReciter = kReciters.firstWhere(
      (r) => r.code == StorageService.reciterCode,
      orElse: () => kReciters.first,
    );
    _initSurahs();
  }

  Future<void> _initSurahs() async {
    final surahs = await QuranService.loadQuran();
    if (!mounted) return;
    final initial = widget.initialSurah ??
        (surahs.isNotEmpty
            ? surahs.firstWhere(
                (s) => s.number == (StorageService.lastSurah > 0 ? StorageService.lastSurah : 1),
                orElse: () => surahs.first,
              )
            : null);

    setState(() {
      _surahs = surahs;
      _selectedSurah = initial;
    });
    await _checkDownloaded();
  }

  Future<void> _checkDownloaded() async {
    if (_selectedSurah == null) return;
    final ok = await _audio.isSurahDownloaded(
      _selectedReciter.code,
      _selectedSurah!.number,
    );
    if (mounted) setState(() => _isDownloaded = ok);
  }

  Future<void> _togglePlay() async {
    if (_selectedSurah == null) return;
    final player = _audio.player;
    if (player.playing) {
      await player.pause();
      await _flushListeningMinutes();
      if (mounted) setState(() {});
      return;
    }

    _playStartTime = DateTime.now();
    try {
      await _audio.playSurah(
        reciterCode: _selectedReciter.code,
        surahNumber: _selectedSurah!.number,
        loopSurah: _loop,
      );
      await StorageService.setReadingRange(
        surahNumber: _selectedSurah!.number,
        fromAyah: 1,
        toAyah: _selectedSurah!.ayahs.length,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تشغيل التلاوة: $e')),
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _flushListeningMinutes() async {
    if (_playStartTime == null) return;
    final elapsed = DateTime.now().difference(_playStartTime!).inMinutes;
    _playStartTime = null;
    if (elapsed > 0) {
      await StorageService.addListeningMinutes(elapsed);
    }
  }

  Future<void> _seekBy(int seconds) async {
    final player = _audio.player;
    final current = player.position;
    final duration = player.duration ?? Duration.zero;
    var target = current + Duration(seconds: seconds);
    if (target < Duration.zero) target = Duration.zero;
    if (duration > Duration.zero && target > duration) target = duration;
    await player.seek(target);
  }

  Future<void> _pickRandomOrNextSurah({bool random = false}) async {
    if (_surahs.isEmpty || _selectedSurah == null) return;
    await _flushListeningMinutes();
    Surah nextSurah;
    if (random) {
      nextSurah = _surahs[Random().nextInt(_surahs.length)];
    } else {
      final idx = _surahs.indexWhere((s) => s.number == _selectedSurah!.number);
      final nextIdx = (idx + 1) % _surahs.length;
      nextSurah = _surahs[nextIdx];
    }
    setState(() {
      _selectedSurah = nextSurah;
      _statusMessage = '';
    });
    await _checkDownloaded();
    await _togglePlay();
  }

  Future<void> _downloadCurrentSurah() async {
    if (_selectedSurah == null) return;
    setState(() {
      _isDownloading = true;
      _statusMessage = 'جاري تنزيل السورة للاستماع دون اتصال...';
    });
    try {
      await _audio.downloadSurah(_selectedReciter.code, _selectedSurah!.number);
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isDownloaded = true;
        _statusMessage = 'تم التنزيل بنجاح • متاحة بدون إنترنت';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _statusMessage = 'تعذر التنزيل: $e';
      });
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _flushListeningMinutes();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surahName = _selectedSurah?.name ?? 'جاري التحميل...';

    return Scaffold(
      appBar: AppBar(title: const Text('مشغل التلاوة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // بطاقة المشغل الرئيسية
          Container(
            padding: const EdgeInsets.all(18),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  surahName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_selectedReciter.name} • ${_selectedReciter.narration}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.gold, fontSize: 13),
                ),
                const SizedBox(height: 16),

                // موجات صوت تفاعلية
                StreamBuilder<PlayerState>(
                  stream: _audio.player.playerStateStream,
                  builder: (context, snap) {
                    final playing = snap.data?.playing ?? false;
                    return SizedBox(
                      height: 44,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(18, (i) {
                          final h = playing
                              ? (12 + ((i * 11) % 28)).toDouble()
                              : (8 + ((i * 5) % 10)).toDouble();
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            width: 5,
                            height: h,
                            decoration: BoxDecoration(
                              color: playing
                                  ? AppTheme.gold
                                  : AppTheme.gold.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),

                // شريط التقدم والوقت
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
                            Text(_fmt(pos), style: const TextStyle(fontSize: 12)),
                            Text(_fmt(dur), style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 8),
                // أزرار التحكم: تكرار / رجوع 10ث / تشغيل / تقديم 10ث / عشوائي
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      tooltip: 'تكرار السورة',
                      icon: Icon(
                        Icons.repeat_rounded,
                        color: _loop ? AppTheme.gold : Colors.grey,
                      ),
                      onPressed: () async {
                        setState(() => _loop = !_loop);
                        await _audio.player.setLoopMode(
                          _loop ? LoopMode.one : LoopMode.off,
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'رجوع 10 ثوانٍ',
                      icon: const Icon(Icons.replay_10_rounded, size: 30),
                      onPressed: () => _seekBy(-10),
                    ),
                    StreamBuilder<PlayerState>(
                      stream: _audio.player.playerStateStream,
                      builder: (context, snap) {
                        final playing = snap.data?.playing ?? false;
                        return CircleAvatar(
                          radius: 30,
                          backgroundColor: AppTheme.primaryGreen,
                          child: IconButton(
                            iconSize: 32,
                            icon: Icon(
                              playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: AppTheme.lightGold,
                            ),
                            onPressed: _togglePlay,
                          ),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'تقديم 10 ثوانٍ',
                      icon: const Icon(Icons.forward_10_rounded, size: 30),
                      onPressed: () => _seekBy(10),
                    ),
                    IconButton(
                      tooltip: 'تشغيل عشوائي',
                      icon: Icon(
                        Icons.shuffle_rounded,
                        color: _shuffle ? AppTheme.gold : Colors.grey,
                      ),
                      onPressed: () {
                        setState(() => _shuffle = !_shuffle);
                        _pickRandomOrNextSurah(random: _shuffle);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: _isDownloading ? null : _downloadCurrentSurah,
                  icon: _isDownloading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _isDownloaded
                              ? Icons.offline_pin_rounded
                              : Icons.download_rounded,
                        ),
                  label: Text(
                    _isDownloaded
                        ? 'محمّلة للاستماع دون اتصال'
                        : 'تنزيل للاستماع دون اتصال',
                  ),
                ),
                if (_statusMessage.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.gold, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),
          // اختيار السورة
          if (_surahs.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: AppTheme.ornateFrame(isDark: isDark),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  isExpanded: true,
                  value: _selectedSurah?.number,
                  items: _surahs
                      .map(
                        (s) => DropdownMenuItem<int>(
                          value: s.number,
                          child: Text('${s.number}. ${s.name}'),
                        ),
                      )
                      .toList(),
                  onChanged: (num) async {
                    if (num == null) return;
                    final s = _surahs.firstWhere((item) => item.number == num);
                    setState(() {
                      _selectedSurah = s;
                      _statusMessage = '';
                    });
                    await _checkDownloaded();
                  },
                ),
              ),
            ),

          const SizedBox(height: 16),
          // قائمة 30 قارئاً: الاسم + الصورة + الرواية
          Text(
            'قائمة القراء (${kReciters.length})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...kReciters.map((reciter) {
            final selected = reciter.code == _selectedReciter.code;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: AppTheme.ornateFrame(isDark: isDark),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      selected ? AppTheme.gold : AppTheme.primaryGreen,
                  child: Text(
                    reciter.avatar,
                    style: TextStyle(
                      color: selected ? AppTheme.darkGreen : AppTheme.lightGold,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  reciter.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(reciter.narration),
                trailing: selected
                    ? const Icon(Icons.check_circle, color: AppTheme.gold)
                    : null,
                onTap: () async {
                  setState(() {
                    _selectedReciter = reciter;
                    _statusMessage = '';
                  });
                  await StorageService.setReciterCode(reciter.code);
                  await _checkDownloaded();
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
