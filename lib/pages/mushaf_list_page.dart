import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/quran_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'surah_view_page.dart';

class MushafListPage extends StatefulWidget {
  final VoidCallback? onOpenSettings;
  const MushafListPage({super.key, this.onOpenSettings});

  @override
  State<MushafListPage> createState() => _MushafListPageState();
}

class _MushafListPageState extends State<MushafListPage> {
  List<Surah> _allSurahs = [];
  List<Surah> _filtered = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final surahs = await QuranService.loadQuran();
    if (!mounted) return;
    setState(() {
      _allSurahs = surahs;
      _filtered = surahs;
      _loading = false;
    });
  }

  void _filter(String query) {
    final q = query.trim();
    if (q.isEmpty) {
      setState(() => _filtered = _allSurahs);
      return;
    }
    setState(() {
      _filtered = _allSurahs.where((s) {
        return s.name.contains(q) ||
            s.englishName.toLowerCase().contains(q.toLowerCase()) ||
            s.number.toString() == q;
      }).toList();
    });
  }

  Future<void> _openSurah(Surah surah) async {
    await StorageService.markSurahOpened(surah.number);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SurahViewPage(
          surah: surah,
          onSettingsChanged: widget.onOpenSettings,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final openedSet = StorageService.openedSurahs.toSet();
    final favSet = StorageService.favorites.toSet();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المصحف الشريف'),
        actions: [
          if (widget.onOpenSettings != null)
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: widget.onOpenSettings,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _filter,
              decoration: InputDecoration(
                hintText: 'ابحث باسم السورة أو رقمها...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.gold),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.gold),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final surah = _filtered[index];
                      final isOpened = openedSet.contains(surah.number);
                      final favKey = '${surah.number}:1';
                      final isFav = favSet.contains(favKey);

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
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: AppTheme.primaryGreen,
                                child: Text(
                                  surah.number.toString(),
                                  style: const TextStyle(
                                    color: AppTheme.lightGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      surah.name,
                                      style: const TextStyle(
                                        fontSize: 17,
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
                              if (isOpened)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Icon(
                                    Icons.check_circle,
                                    size: 18,
                                    color: AppTheme.gold,
                                  ),
                                ),
                              IconButton(
                                icon: Icon(
                                  isFav ? Icons.bookmark : Icons.bookmark_border,
                                  color: AppTheme.gold,
                                ),
                                onPressed: () async {
                                  await StorageService.toggleFavorite(
                                    favKey.toString(),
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
    );
  }
}
