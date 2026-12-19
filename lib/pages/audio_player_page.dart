import 'dart:async';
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
  final VoidCallback? onSettingsChanged;
  const AudioPlayerPage({super.key, this.initialSurah, this.onSettingsChanged});
  @override
  State<AudioPlayerPage> createState() => _AudioPlayerPageState();
}

class _AudioPlayerPageState extends State<AudioPlayerPage> {
  final AudioService _audio = AudioService();
  List<Surah> _surahs = [];
  Surah? _surah;
  late String _reciterCode;
  double _speed = 1.0;
  bool _loopSurah = false, _downloaded = false, _downloading = false;
  int _listenSeconds = 0;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _reciterCode = StorageService.reciterCode;
    _load();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Reciter get _reciter => kReciters.firstWhere(
        (r) => r.code == _reciterCode,
        orElse: () => kReciters.first,
      );

  Future<void> _load() async {
    final list = await QuranService.loadQuran();
    if (!mounted) return;
    final picked = widget.initialSurah ?? (list.isNotEmpty ? list.first : null);
    setState(() { _surahs = list; _surah = picked; });
    if (picked != null) _checkDownload(picked.number);
  }

  Future<void> _checkDownload(int num) async {
    final ok = await _audio.isSurahDownloaded(_reciterCode, num);
    if (mounted) setState(() => _downloaded = ok);
  }

  void _syncTimer(bool playing) {
    _tick?.cancel();
    if (!playing) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (_) async {
      _listenSeconds++;
      if (_listenSeconds % 60 == 0) {
        await StorageService.addListeningMinutes(1);
        if (mounted) setState(() {});
      }
    });
  }

  Future<void> _togglePlay() async {
    final s = _surah;
    if (s == null) return;
    try {
      if (_audio.player.playing) {
        await _audio.player.pause();
        _syncTimer(false);
      } else {
        await _audio.playSurah(
          reciterCode: _reciterCode, surahNumber: s.number,
          speed: _speed, loopSurah: _loopSurah,
        );
        _syncTimer(true);
      }
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر التشغيل: $e')));
    }
  }
  Future<void> _download() async {
    final s = _surah;
    if (s == null) return;
    setState(() => _downloading = true);
    try {
      await _audio.downloadSurah(_reciterCode, s.number);
      if (mounted) setState(() { _downloading = false; _downloaded = true; });
    } catch (_) {
      if (mounted) setState(() => _downloading = false);
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Column(
        children: [
          IslamicCurvedHeader(
            title: 'مشغل التلاوة',
            subtitle: 'الاستماع الحقيقي: ${StorageService.listeningMinutes} دقيقة',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.emeraldCardDecoration,
                  child: Column(
                    children: [
                      const Icon(Icons.headphones_rounded, size: 46, color: AppTheme.lightGold),
                      const SizedBox(height: 8),
                      Text(_surah?.name ?? 'اختر سورة', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      Text('${_reciter.name} • ${_reciter.narration}', style: const TextStyle(color: AppTheme.lightGold, fontSize: 13)),
                      const GoldOrnamentDivider(),
                      StreamBuilder<Duration>(
                        stream: _audio.player.positionStream,
                        builder: (_, s) {
                          final pos = s.data ?? Duration.zero;
                          final dur = _audio.player.duration ?? Duration.zero;
                          final max = dur.inMilliseconds > 0 ? dur.inMilliseconds.toDouble() : 1.0;
                          return Column(
                            children: [
                              Slider(
                                activeColor: AppTheme.lightGold,
                                inactiveColor: Colors.white24,
                                value: dur.inMilliseconds > 0 ? pos.inMilliseconds.clamp(0, dur.inMilliseconds).toDouble() : 0,
                                max: max,
                                onChanged: (v) => _audio.player.seek(Duration(milliseconds: v.round())),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [Text(_fmt(pos), style: const TextStyle(color: Colors.white70)), Text(_fmt(dur), style: const TextStyle(color: Colors.white70))],
                              ),
                            ],
                          );
                        },
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(icon: const Icon(Icons.skip_previous, color: Colors.white, size: 32), onPressed: () => _stepSurah(-1)),
                          const SizedBox(width: 12),
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AppTheme.gold,
                            child: StreamBuilder<PlayerState>(
                              stream: _audio.player.playerStateStream,
                              builder: (_, s) => IconButton(
                                icon: Icon((s.data?.playing ?? false) ? Icons.pause : Icons.play_arrow, color: AppTheme.primaryGreen, size: 34),
                                onPressed: _togglePlay,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton(icon: const Icon(Icons.skip_next, color: Colors.white, size: 32), onPressed: () => _stepSurah(1)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.ornateFrame(isDark: isDark),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _reciterCode, isExpanded: true,
                        decoration: InputDecoration(labelText: 'القارئ', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                        items: kReciters.map((r) => DropdownMenuItem(value: r.code, child: Text('${r.name} • ${r.narration}'))).toList(),
                        onChanged: (v) async {
                          if (v == null) return;
                          setState(() => _reciterCode = v);
                          await StorageService.setReciterCode(v);
                          if (_surah != null) _checkDownload(_surah!.number);
                          widget.onSettingsChanged?.call();
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<int>(
                        initialValue: _surah?.number, isExpanded: true,
                        decoration: InputDecoration(labelText: 'السورة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                        items: _surahs.map((s) => DropdownMenuItem(value: s.number, child: Text('${s.number}. ${s.name}'))).toList(),
                        onChanged: (n) {
                          if (n == null) return;
                          final found = _surahs.firstWhere((item) => item.number == n);
                          setState(() => _surah = found);
                          _checkDownload(found.number);
                        },
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8, runSpacing: 8,
                        children: [
                          FilterChip(label: const Text('تكرار السورة'), selected: _loopSurah, onSelected: (v) => setState(() => _loopSurah = v)),
                          DropdownButton<double>(
                            value: _speed,
                            items: const [0.75, 1.0, 1.25, 1.5].map((x) => DropdownMenuItem(value: x, child: Text('السرعة ${x}x'))).toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _speed = v);
                              _audio.player.setSpeed(v);
                            },
                          ),
                          ElevatedButton.icon(
                            onPressed: _downloading ? null : _download,
                            icon: Icon(_downloaded ? Icons.offline_pin : Icons.download),
                            label: Text(_downloaded ? 'محمّلة' : 'تحميل'),
                          ),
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

  void _stepSurah(int delta) {
    if (_surahs.isEmpty || _surah == null) return;
    final idx = _surahs.indexWhere((s) => s.number == _surah!.number);
    final next = _surahs[(idx + delta).clamp(0, _surahs.length - 1)];
    setState(() => _surah = next);
    _checkDownload(next.number);
  }
}
