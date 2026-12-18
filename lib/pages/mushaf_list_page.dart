import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/reciter_model.dart';
import '../models/surah_model.dart';
import '../services/audio_service.dart';
import '../services/quran_service.dart';
import '../services/reciters_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'audio_player_page.dart';
import 'surah_view_page.dart';

class MushafListPage extends StatefulWidget {
  final VoidCallback? onOpenSettings;
  const MushafListPage({super.key, this.onOpenSettings});

  @override
  State<MushafListPage> createState() => _MushafListPageState();
}

class _MushafListPageState extends State<MushafListPage> {
  final AudioService _audio = AudioService();

  List<Surah> _allSurahs = [];
  bool _loading = true;
  String? _errorMessage;
  String _searchQuery = '';
  bool _onlyFavorites = false;
  int _bottomTab = 0; // 0: Read, 1: Audio, 2: Bookmarks, 3: Settings

  Reciter get _currentReciter => kReciters.firstWhere(
        (r) => r.code == StorageService.reciterCode,
        orElse: () => kReciters.first,
      );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    final surahs = await QuranService.loadQuran();
    if (!mounted) return;

    if (surahs.isEmpty) {
      setState(() {
        _loading = false;
        _allSurahs = [];
        _errorMessage = QuranService.lastError ??
            'تعذر تحميل ملف القرآن من assets/quran.json.';
      });
    } else {
      setState(() {
        _loading = false;
        _allSurahs = surahs;
        _errorMessage = null;
      });
    }
  }

  List<Surah> get _filteredSurahs {
    final favs = StorageService.favorites.toSet();
    final memorizedSurahs = StorageService.memorizedAyahs
        .map((e) => e.split(':').first)
        .toSet();

    return _allSurahs.where((s) {
      if (_bottomTab == 2) {
        final inFav = favs.contains('${s.number}');
        final hasMem = memorizedSurahs.contains('${s.number}');
        if (!inFav && !hasMem) return false;
      } else if (_onlyFavorites && !favs.contains('${s.number}')) {
        return false;
      }

      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return s.name.toLowerCase().contains(q) ||
          s.englishName.toLowerCase().contains(q) ||
          '${s.number}' == q;
    }).toList();
  }

  Future<void> _toggleTopAudio() async {
    final targetSurah = _allSurahs.isEmpty
        ? 1
        : (StorageService.lastSurah > 0 ? StorageService.lastSurah : 1);
    try {
      if (_audio.player.playing) {
        await _audio.player.pause();
      } else {
        await _audio.playSurah(
          reciterCode: _currentReciter.code,
          surahNumber: targetSurah,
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

  Future<void> _openSurah(Surah surah) async {
    await StorageService.setReadingRange(
      surahNumber: surah.number,
      fromAyah: 1,
      toAyah: surah.ayahs.length,
    );
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SurahViewPage(surah: surah)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _onBottomTabSelected(int index) async {
    if (index == 1) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AudioPlayerPage(
            initialSurah: _allSurahs.isNotEmpty ? _allSurahs.first : null,
          ),
        ),
      );
      if (mounted) setState(() => _bottomTab = 0);
      return;
    }

    if (index == 3) {
      widget.onOpenSettings?.call();
      return;
    }

    setState(() {
      _bottomTab = index;
      _onlyFavorites = index == 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favs = StorageService.favorites.toSet();
    final list = _filteredSurahs;

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 44, 16, 16),
            decoration: const BoxDecoration(
              color: AppTheme.primaryGreen,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              border: Border(bottom: BorderSide(color: AppTheme.gold, width: 2)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'المصحف الشريف',
                          style: TextStyle(
                            color: AppTheme.lightGold,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'رسم عثماني • 114 سورة',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                    FilterChip(
                      selected: _onlyFavorites,
                      onSelected: (v) => setState(() => _onlyFavorites = v),
                      label: Text(
                        'المفضلة (${favs.length})',
                        style: TextStyle(
                          color: _onlyFavorites
                              ? AppTheme.darkGreen
                              : AppTheme.lightGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      selectedColor: AppTheme.gold,
                      backgroundColor: AppTheme.darkGreen,
                      checkmarkColor: AppTheme.darkGreen,
                      side: const BorderSide(color: AppTheme.gold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // مشغل تلاوة في الأعلى: اسم القارئ + موجات صوت + تشغيل / إيقاف
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.darkGreen,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.gold),
                  ),
                  child: Row(
                    children: [
                      StreamBuilder<PlayerState>(
                        stream: _audio.player.playerStateStream,
                        builder: (context, snap) {
                          final playing = snap.data?.playing ?? false;
                          return IconButton(
                            icon: Icon(
                              playing
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_filled,
                              color: AppTheme.gold,
                              size: 30,
                            ),
                            onPressed: _toggleTopAudio,
                          );
                        },
                      ),
                      Expanded(
                        child: Text(
                          _currentReciter.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.lightGold,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      StreamBuilder<PlayerState>(
                        stream: _audio.player.playerStateStream,
                        builder: (context, snap) {
                          final playing = snap.data?.playing ?? false;
                          return Row(
                            children: List.generate(7, (i) {
                              final h = playing
                                  ? (8 + ((i * 7) % 16)).toDouble()
                                  : 6.0;
                              return Container(
                                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                width: 3.5,
                                height: h,
                                decoration: BoxDecoration(
                                  color: AppTheme.gold,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              );
                            }),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: const TextStyle(color: Colors.black87),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم السورة أو رقمها...',
                    hintStyle: const TextStyle(color: Colors.black45, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryGreen),
                    filled: true,
                    fillColor: AppTheme.mushafPaper,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 14,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.gold, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppTheme.lightGold,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.gold),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(_errorMessage!, textAlign: TextAlign.center),
                        ),
                      )
                    : list.isEmpty
                        ? const Center(child: Text('لا توجد سور مطابقة.'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(14),
                            itemCount: list.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final surah = list[index];
                              final isFav = favs.contains('${surah.number}');

                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => _openSurah(surah),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: AppTheme.ornateFrame(isDark: isDark),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryGreen,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppTheme.gold,
                                            width: 1.8,
                                          ),
                                        ),
                                        child: Text(
                                          '${surah.number}',
                                          style: const TextStyle(
                                            color: AppTheme.lightGold,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              surah.name,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              '${surah.revelationType} • ${surah.ayahs.length} آية',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          isFav
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: isFav ? AppTheme.gold : Colors.grey,
                                        ),
                                        onPressed: () async {
                                          await StorageService.toggleFavorite(
                                            surah.number,
                                          );
                                          if (mounted) setState(() {});
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomTab,
        onDestinationSelected: _onBottomTabSelected,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Read'),
          NavigationDestination(icon: Icon(Icons.headphones), label: 'Audio'),
          NavigationDestination(icon: Icon(Icons.bookmarks), label: 'Bookmarks'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
