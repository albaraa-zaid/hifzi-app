import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/quran_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'surah_view_page.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  List<Surah> _surahs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    final surahs = await QuranService.loadQuran();
    if (!mounted) return;
    setState(() {
      _surahs = surahs;
      _loading = false;
    });
  }

  List<Surah> get _favoriteSurahs {
    final favIds = StorageService.favorites.toSet();
    return _surahs.where((s) => favIds.contains('${s.number}')).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final memorizedCount = StorageService.memorizedAyahs.length;
    final dailyGoal = StorageService.dailyGoal;
    final goalRatio =
        dailyGoal > 0 ? (memorizedCount / dailyGoal).clamp(0.0, 1.0) : 0.0;
    final goalPercent = (goalRatio * 100).round();

    final listeningMinutes = StorageService.listeningMinutes;
    final streakDays = StorageService.streakDays;
    final activeDays = StorageService.activeDaysCount;
    final weekly = StorageService.getLast7DaysActivity();
    final maxWeekly = weekly.fold<int>(0, (a, b) => a > b ? a : b);

    final dayLabels = const ['س', 'أ', 'إ', 'ث', 'أر', 'خ', 'ج'];
    final favSurahs = _favoriteSurahs;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadSurahs();
          if (mounted) setState(() {});
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
              decoration: const BoxDecoration(
                color: AppTheme.primaryGreen,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
                border: Border(
                  bottom: BorderSide(color: AppTheme.gold, width: 2.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'التقدم والإحصائيات',
                    style: TextStyle(
                      color: AppTheme.lightGold,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'الآيات المحفوظة: $memorizedCount • $goalPercent% من الهدف ($dailyGoal آيات)',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: goalRatio,
                      minHeight: 8,
                      backgroundColor: Colors.white12,
                      color: AppTheme.gold,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 4 بطاقات إحصائيات حقيقية
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.45,
                    children: [
                      _MetricCard(
                        label: 'آية مقروءة',
                        value: '$memorizedCount',
                        icon: Icons.menu_book_rounded,
                        isDark: isDark,
                      ),
                      _MetricCard(
                        label: 'دقيقة استماع',
                        value: '$listeningMinutes',
                        icon: Icons.headphones_rounded,
                        isDark: isDark,
                      ),
                      _MetricCard(
                        label: 'يوم متتالي',
                        value: '$streakDays',
                        icon: Icons.local_fire_department_rounded,
                        isDark: isDark,
                      ),
                      _MetricCard(
                        label: 'يوم نشط',
                        value: '$activeDays',
                        icon: Icons.calendar_today_rounded,
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // رسم نشاط الأسبوع (7 أيام)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.ornateFrame(isDark: isDark),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'نشاط الأسبوع (7 أيام)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 120,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(7, (i) {
                              final val = weekly[i];
                              final ratio =
                                  maxWeekly > 0 ? (val / maxWeekly) : 0.0;
                              return Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      '$val',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 250),
                                      width: 20,
                                      height: (ratio * 72).clamp(6, 72),
                                      decoration: BoxDecoration(
                                        color: val > 0
                                            ? AppTheme.gold
                                            : AppTheme.gold
                                                .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      dayLabels[i],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // هدفك اليومي + %
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.ornateFrame(isDark: isDark),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'هدفك اليومي',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '$memorizedCount من $dailyGoal آيات',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '$goalPercent%',
                          style: const TextStyle(
                            color: AppTheme.gold,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // المفضلة الحقيقية من StorageService.favorites
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.ornateFrame(isDark: isDark),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'المفضلة',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '${favSurahs.length} سورة',
                              style: const TextStyle(
                                color: AppTheme.gold,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_loading)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(
                                color: AppTheme.gold,
                              ),
                            ),
                          )
                        else if (favSurahs.isEmpty)
                          const Text(
                            'لا توجد سور في المفضلة بعد. أضف أي سورة من صفحة المصحف بالضغط على قلب المفضلة.',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          )
                        else
                          ...favSurahs.map(
                            (surah) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.primaryGreen,
                                child: Text(
                                  '${surah.number}',
                                  style: const TextStyle(
                                    color: AppTheme.lightGold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              title: Text(
                                surah.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '${surah.revelationType} • ${surah.ayahs.length} آية',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: const Icon(
                                Icons.chevron_left_rounded,
                                color: AppTheme.gold,
                              ),
                              onTap: () async {
                                await StorageService.setReadingRange(
                                  surahNumber: surah.number,
                                  fromAyah: 1,
                                  toAyah: surah.ayahs.length,
                                );
                                if (!mounted) return;
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SurahViewPage(surah: surah),
                                  ),
                                );
                                if (mounted) setState(() {});
                              },
                            ),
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
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isDark;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.ornateFrame(isDark: isDark),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.gold, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
