import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/quran_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'surah_view_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onOpenMushaf;
  final VoidCallback onOpenQuizzes;
  final VoidCallback onOpenStats;
  final VoidCallback onOpenAudioRecitation;

  const HomePage({
    super.key,
    required this.onOpenMushaf,
    required this.onOpenQuizzes,
    required this.onOpenStats,
    required this.onOpenAudioRecitation,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Surah> _surahs = [];

  @override
  void initState() {
    super.initState();
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    final s = await QuranService.loadQuran();
    if (mounted) setState(() => _surahs = s);
  }

  Future<void> _continueReading() async {
    if (_surahs.isEmpty) {
      widget.onOpenMushaf();
      return;
    }
    final lastId = StorageService.lastSurah;
    final target = _surahs.firstWhere(
      (s) => s.number == (lastId > 0 ? lastId : 1),
      orElse: () => _surahs.first,
    );
    await StorageService.setReadingRange(
      surahNumber: target.number,
      fromAyah: StorageService.lastFromAyah,
      toAyah: StorageService.lastToAyah,
    );
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SurahViewPage(surah: target)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userName = StorageService.userName.trim().isEmpty
        ? 'ضيفنا الكريم'
        : StorageService.userName.trim();
    final streak = StorageService.streakDays;
    final goal = StorageService.dailyGoal;
    final memorized = StorageService.memorizedAyahs.length;
    final goalPercent = goal > 0 ? (memorized / goal).clamp(0.0, 1.0) : 0.0;

    final lastSurahNum = StorageService.lastSurah;
    final lastSurahName = lastSurahNum > 0 && _surahs.isNotEmpty
        ? _surahs
            .firstWhere(
              (s) => s.number == lastSurahNum,
              orElse: () => _surahs.first,
            )
            .name
        : 'لم تبدأ بعد';

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadSurahs();
          if (mounted) setState(() {});
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // الترويسة: تحية + اسم المستخدم + سلسلة الأيام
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'السلام عليكم،',
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            userName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.darkGreen,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppTheme.gold),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🔥', style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Text(
                              '$streak يوم',
                              style: const TextStyle(
                                color: AppTheme.lightGold,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // هدف اليوم + دائرة تقدم %
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.darkGreen.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.gold.withValues(alpha: 0.8)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 64,
                          height: 64,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: goalPercent,
                                strokeWidth: 6,
                                backgroundColor: Colors.white12,
                                color: AppTheme.gold,
                              ),
                              Text(
                                '${(goalPercent * 100).round()}%',
                                style: const TextStyle(
                                  color: AppTheme.lightGold,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'هدف اليوم',
                                style: TextStyle(
                                  color: AppTheme.lightGold,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'حفظ $goal آيات • المحفوظ فعلياً: $memorized آية',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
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

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // بطاقة متابعة الحفظ
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: AppTheme.ornateFrame(isDark: isDark),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppTheme.primaryGreen,
                          child: Icon(
                            Icons.bookmark_rounded,
                            color: AppTheme.lightGold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'متابعة الحفظ',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lastSurahNum > 0
                                    ? '$lastSurahName • من آية ${StorageService.lastFromAyah} إلى ${StorageService.lastToAyah}'
                                    : 'افتح سورة من المصحف للبدء',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _continueReading,
                          child: const Text('متابعة'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // بطاقة التسميع + بطاقة مراجعة اليوم
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: widget.onOpenAudioRecitation,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: AppTheme.ornateFrame(isDark: isDark),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.mic_rounded, color: AppTheme.gold),
                                SizedBox(height: 8),
                                Text(
                                  'التسميع الصوتي',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'أكمل بعد القارئ',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: widget.onOpenQuizzes,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: AppTheme.ornateFrame(isDark: isDark),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.fact_check_rounded, color: AppTheme.gold),
                                const SizedBox(height: 8),
                                const Text(
                                  'مراجعة اليوم',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  StorageService.lastQuizScore,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 4 أدوات سريعة
                  const Text(
                    'أدوات سريعة',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.2,
                    children: [
                      _QuickToolCard(
                        icon: Icons.add_circle_outline,
                        label: 'حفظ جديد',
                        isDark: isDark,
                        onTap: widget.onOpenMushaf,
                      ),
                      _QuickToolCard(
                        icon: Icons.history_edu_rounded,
                        label: 'مراجعة',
                        isDark: isDark,
                        onTap: widget.onOpenQuizzes,
                      ),
                      _QuickToolCard(
                        icon: Icons.record_voice_over_rounded,
                        label: 'تسميع صوتي',
                        isDark: isDark,
                        onTap: widget.onOpenAudioRecitation,
                      ),
                      _QuickToolCard(
                        icon: Icons.bar_chart_rounded,
                        label: 'تقاريري',
                        isDark: isDark,
                        onTap: widget.onOpenStats,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // حديث شريف في الأسفل
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.gold, width: 1.5),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome, color: AppTheme.gold, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'حديث شريف',
                              style: TextStyle(
                                color: AppTheme.primaryGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          '«خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ»',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            height: 1.7,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'رواه البخاري',
                          textAlign: TextAlign.left,
                          style: TextStyle(fontSize: 12, color: Colors.grey),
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

class _QuickToolCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickToolCard({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: AppTheme.ornateFrame(isDark: isDark),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.gold),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
