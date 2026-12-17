import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/quran_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'surah_view_page.dart';

class MushafListPage extends StatefulWidget {
  const MushafListPage({super.key});

  @override
  State<MushafListPage> createState() => _MushafListPageState();
}

class _MushafListPageState extends State<MushafListPage> {
  List<Surah> _allSurahs = [];
  bool _loading = true;
  String? _errorMessage;
  String _searchQuery = '';
  bool _onlyFavorites = false;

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
            'تعذر تحميل ملف القرآن من assets/quran.json. تحقق من خطوة التنزيل في build.yml ومن pubspec.yaml.';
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
    return _allSurahs.where((s) {
      if (_onlyFavorites && !favs.contains('${s.number}')) {
        return false;
      }
      if (_searchQuery.trim().isEmpty) return true;
      final q = _searchQuery.trim().toLowerCase();
      return s.name.toLowerCase().contains(q) ||
          s.englishName.toLowerCase().contains(q) ||
          '${s.number}' == q;
    }).toList();
  }

  Future<void> _openSurah(Surah surah) async {
    await StorageService.setLastSurah(surah.number);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SurahViewPage(surah: surah)),
    );
    if (mounted) setState(() {});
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
            padding: const EdgeInsets.fromLTRB(16, 44, 16, 18),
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
                          '114 سورة • يعمل 100% بدون إنترنت',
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
                          color: _onlyFavorites ? AppTheme.darkGreen : AppTheme.lightGold,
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
                TextField(
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: const TextStyle(color: Colors.black87),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم السورة أو رقمها (مثال: البقرة أو 2)...',
                    hintStyle: const TextStyle(color: Colors.black45, fontSize: 13),
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryGreen),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppTheme.primaryGreen),
                            onPressed: () => setState(() => _searchQuery = ''),
                          )
                        : null,
                    filled: true,
                    fillColor: AppTheme.mushafPaper,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.gold, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppTheme.lightGold, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: AppTheme.gold),
                        SizedBox(height: 12),
                        Text('جاري تحميل السور من الملف المحلي...'),
                      ],
                    ),
                  )
                : _errorMessage != null
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: AppTheme.ornateFrame(isDark: isDark),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.error_outline, color: Colors.red, size: 26),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'تشخيص مشكلة تحميل المصحف',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: SelectableText(
                                  _errorMessage!,
                                  style: const TextStyle(fontSize: 13, height: 1.5),
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _loadData,
                                icon: const Icon(Icons.refresh),
                                label: const Text('إعادة المحاولة'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : list.isEmpty
                        ? Center(
                            child: Text(
                              _onlyFavorites
                                  ? 'لا توجد سور في المفضلة بعد.'
                                  : 'لا توجد نتائج مطابقة للبحث.',
                              style: const TextStyle(fontSize: 15),
                            ),
                          )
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
                                            const SizedBox(height: 2),
                                            Text(
                                              '${surah.revelationType} • ${surah.ayahs.length} آية • ${surah.englishName}',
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
                                          isFav ? Icons.favorite : Icons.favorite_border,
                                          color: isFav ? AppTheme.gold : Colors.grey,
                                        ),
                                        onPressed: () async {
                                          await StorageService.toggleFavorite(surah.number);
                                          if (mounted) setState(() {});
                                        },
                                      ),
                                      const Icon(
                                        Icons.chevron_left_rounded,
                                        color: AppTheme.gold,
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
