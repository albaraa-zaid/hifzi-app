import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class HomeSummary {
  final String userName;
  final int streak;
  final int dailyGoal;
  final int todaySaved;
  final int totalSaved;
  final int favoritesCount;
  final int lastSurah;
  final int lastAyah;

  const HomeSummary({
    required this.userName,
    required this.streak,
    required this.dailyGoal,
    required this.todaySaved,
    required this.totalSaved,
    required this.favoritesCount,
    required this.lastSurah,
    required this.lastAyah,
  });
}

class HomePage extends StatelessWidget {
  final List<Surah> surahs;
  final HomeSummary summary;
  final bool isDark;
  final VoidCallback onOpenMushaf;
  final VoidCallback onOpenRepeat;
  final VoidCallback onOpenQuiz;
  final VoidCallback onOpenAudioTest;
  final VoidCallback onOpenStats;
  final VoidCallback onRefresh;

  const HomePage({
    super.key,
    required this.surahs,
    required this.summary,
    required this.isDark,
    required this.onOpenMushaf,
    required this.onOpenRepeat,
    required this.onOpenQuiz,
    required this.onOpenAudioTest,
    required this.onOpenStats,
    required this.onRefresh,
  });

  String get _surahName {
    final match = surahs.where((s) => s.number == summary.lastSurah);
    if (match.isEmpty) return 'البقرة';
    return match.first.name.replaceFirst('سُورَةُ ', '');
  }

  int get _surahTotalAyahs {
    final match = surahs.where((s) => s.number == summary.lastSurah);
    if (match.isEmpty) return 286;
    return match.first.ayahs.length;
  }

  @override
  Widget build(BuildContext context) {
    final goal = summary.dailyGoal <= 0 ? 5 : summary.dailyGoal;
    final ratio = (summary.todaySaved / goal).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();
    final cardBg = isDark ? AppTheme.cardDark : Colors.white;
    final textColor = isDark ? AppTheme.inkDark : AppTheme.inkLight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: RefreshIndicator(
        color: AppTheme.gold,
        onRefresh: () async => onRefresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            // الترويسة الزمردية
            Container(
              margin: const EdgeInsets.symmetric(horizontal: -16),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [AppTheme.emeraldDark, AppTheme.cardDark]
                      : [AppTheme.emeraldDark, AppTheme.emerald],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'حفظي',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'احفظ • راجع • أتقن',
                            style: TextStyle(color: AppTheme.gold, fontSize: 12),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.gold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_fire_department_rounded,
                              color: Colors.orangeAccent,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${summary.streak} يوم متتالٍ',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    summary.userName.isEmpty
                        ? 'السلام عليكم'
                        : 'السلام عليكم، ${summary.userName}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'بارك الله في يومك، واصل حفظك بتتبع حقيقي',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // بطاقة هدف اليوم الحقيقي
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.gold.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 78,
                    height: 78,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: ratio,
                          strokeWidth: 7,
                          backgroundColor: AppTheme.gold.withValues(alpha: 0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppTheme.emerald,
                          ),
                        ),
                        Text(
                          '$percent%',
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.emerald.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'هدف اليوم',
                            style: TextStyle(
                              color: AppTheme.emerald,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'حفظ $goal آيات',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'أنجزت ${summary.todaySaved} من $goal آيات • الإجمالي: ${summary.totalSaved}',
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 36,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.emerald,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: onOpenRepeat,
                            icon: const Icon(Icons.play_arrow_rounded, size: 18),
                            label: const Text('أكمل الحفظ'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // متابعة الحفظ
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'متابعة الحفظ',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: onOpenMushaf,
                  child: const Text(
                    'عرض الكل <',
                    style: TextStyle(color: AppTheme.gold),
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.emeraldDark, AppTheme.emerald],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'سورة $_surahName',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'الآية ${summary.lastAyah} من $_surahTotalAyahs • محفوظ فعلياً: ${summary.totalSaved}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.gold,
                      foregroundColor: AppTheme.emeraldDark,
                    ),
                    onPressed: onOpenMushaf,
                    icon: const Icon(Icons.menu_book_rounded, size: 18),
                    label: const Text('المصحف'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // بطاقتا مراجعة اليوم والتسميع
            Row(
              children: [
                Expanded(
                  child: _ActionTile(
                    cardBg: cardBg,
                    textColor: textColor,
                    icon: Icons.autorenew_rounded,
                    title: 'مراجعة اليوم',
                    subtitle: '${summary.favoritesCount} آية في المفضلة',
                    onTap: onOpenRepeat,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionTile(
                    cardBg: cardBg,
                    textColor: textColor,
                    icon: Icons.quiz_rounded,
                    title: 'الاختبارات',
                    subtitle: 'اختبر حفظك الآن',
                    onTap: onOpenQuiz,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // أدوات سريعة
            Text(
              'أدوات سريعة',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _QuickTool(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'حفظ جديد',
                  onTap: onOpenRepeat,
                ),
                _QuickTool(
                  icon: Icons.mic_rounded,
                  label: 'تسميع صوتي',
                  onTap: onOpenAudioTest,
                ),
                _QuickTool(
                  icon: Icons.quiz_outlined,
                  label: 'اختبار',
                  onTap: onOpenQuiz,
                ),
                _QuickTool(
                  icon: Icons.bar_chart_rounded,
                  label: 'تقاريري',
                  onTap: onOpenStats,
                ),
              ],
            ),

            const SizedBox(height: 18),

            // حديث شريف
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.gold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.gold.withValues(alpha: 0.45)),
              ),
              child: Column(
                children: [
                  Text(
                    '«خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ»',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'رواه البخاري',
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.7),
                      fontSize: 12,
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

class _ActionTile extends StatelessWidget {
  final Color cardBg;
  final Color textColor;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.cardBg,
    required this.textColor,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.gold.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.emerald, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickTool extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickTool({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.emerald.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppTheme.emerald),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

Future<HomeSummary> loadHomeSummary() async {
  final name = await StorageService.getUserName();
  final streak = await StorageService.getStreakDays();
  final dailyGoal = await StorageService.getDailyGoal();
  final todaySaved = await StorageService.getTodaySavedCount();
  final savedKeys = await StorageService.getSavedAyahKeys();
  final favorites = await StorageService.getFavorites();
  final pos = await StorageService.getLastPosition();

  return HomeSummary(
    userName: name,
    streak: streak,
    dailyGoal: dailyGoal,
    todaySaved: todaySaved,
    totalSaved: savedKeys.length,
    favoritesCount: favorites.length,
    lastSurah: pos.surah,
    lastAyah: pos.ayah,
  );
}
