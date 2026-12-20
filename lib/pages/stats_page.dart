import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class StatsData {
  final int totalSaved;
  final int todaySaved;
  final int dailyGoal;
  final int activeDays;
  final int streak;
  final int listeningMinutes;
  final List<int> last7DaysMinutes;
  final List<String> favorites;
  final int lastQuizScore;
  final int quizPoints;

  const StatsData({
    required this.totalSaved,
    required this.todaySaved,
    required this.dailyGoal,
    required this.activeDays,
    required this.streak,
    required this.listeningMinutes,
    required this.last7DaysMinutes,
    required this.favorites,
    required this.lastQuizScore,
    required this.quizPoints,
  });
}

Future<StatsData> loadStatsData() async {
  final saved = await StorageService.getSavedAyahKeys();
  final todaySaved = await StorageService.getTodaySavedCount();
  final dailyGoal = await StorageService.getDailyGoal();
  final activeDays = await StorageService.getActiveDaysCount();
  final streak = await StorageService.getStreakDays();
  final minutes = await StorageService.getListeningMinutes();
  final week = await StorageService.getLast7DaysMinutes();
  final favs = (await StorageService.getFavorites()).toList()..sort();
  final quiz = await StorageService.getQuizStats();

  return StatsData(
    totalSaved: saved.length,
    todaySaved: todaySaved,
    dailyGoal: dailyGoal,
    activeDays: activeDays,
    streak: streak,
    listeningMinutes: minutes,
    last7DaysMinutes: week,
    favorites: favs,
    lastQuizScore: quiz.lastScore,
    quizPoints: quiz.points,
  );
}

class StatsPage extends StatelessWidget {
  final List<Surah> surahs;
  final StatsData data;
  final bool isDark;
  final VoidCallback onOpenRepeat;
  final VoidCallback onRefresh;

  const StatsPage({
    super.key,
    required this.surahs,
    required this.data,
    required this.isDark,
    required this.onOpenRepeat,
    required this.onRefresh,
  });

  static const List<String> _dayLabels = [
    'سبت',
    'أحد',
    'إثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
  ];

  String _formatFavorite(String key) {
    final parts = key.split(':');
    if (parts.length != 2) return key;
    final sNum = int.tryParse(parts[0]) ?? 0;
    final aNum = int.tryParse(parts[1]) ?? 0;
    final match = surahs.where((s) => s.number == sNum);
    final name = match.isEmpty ? 'سورة $sNum' : match.first.name;
    return '$name • الآية $aNum';
  }

  @override
  Widget build(BuildContext context) {
    final goal = data.dailyGoal <= 0 ? 5 : data.dailyGoal;
    final ratio = (data.todaySaved / goal).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();
    final maxBar = data.last7DaysMinutes.fold<int>(
      1,
      (prev, v) => v > prev ? v : prev,
    );
    final cardBg = isDark ? AppTheme.cardDark : Colors.white;
    final textColor = isDark ? AppTheme.inkDark : AppTheme.inkLight;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: RefreshIndicator(
        color: AppTheme.gold,
        onRefresh: () async => onRefresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
          children: [
            // بطاقة الآيات المحفوظة
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.gold.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'الآيات المحفوظة',
                          style: TextStyle(
                            color: AppTheme.emerald,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${data.totalSaved} آية محفوظة',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data.totalSaved == 0
                              ? 'لم تقم بحفظ أي آية بعد؛ كل آية تبدأ بخطوة.'
                              : 'أنجزت اليوم ${data.todaySaved} من $goal آيات.',
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 74,
                    height: 74,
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
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 4 مؤشرات حقيقية
            Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    cardBg: cardBg,
                    textColor: textColor,
                    label: 'يوم نشط',
                    value: '${data.activeDays}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStat(
                    cardBg: cardBg,
                    textColor: textColor,
                    label: 'يوم متتالٍ',
                    value: '${data.streak}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStat(
                    cardBg: cardBg,
                    textColor: textColor,
                    label: 'دقيقة استماع',
                    value: '${data.listeningMinutes}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStat(
                    cardBg: cardBg,
                    textColor: textColor,
                    label: 'نقاط الاختبار',
                    value: '${data.quizPoints}',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // نشاط آخر 7 أيام
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'نشاط آخر 7 أيام (دقائق الاستماع الفعلية)',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 120,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(7, (i) {
                        final mins = data.last7DaysMinutes[i];
                        final h = ((mins / maxBar) * 76).clamp(6.0, 76.0);
                        return Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '$mins',
                                style: const TextStyle(fontSize: 11),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 22,
                                height: h,
                                decoration: BoxDecoration(
                                  color: mins > 0
                                      ? AppTheme.emerald
                                      : AppTheme.gold.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _dayLabels[i],
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                  if (data.listeningMinutes == 0) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'لا يوجد نشاط مسجل بعد؛ استمع للتلاوة أو ثبّت آية لبدء السلسلة.',
                      style: TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 14),

            // المفضلة الحقيقية
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'المفضلة (${data.favorites.length})',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      TextButton(
                        onPressed: onOpenRepeat,
                        child: const Text('ابدأ التكرار'),
                      ),
                    ],
                  ),
                  if (data.favorites.isEmpty)
                    const Text(
                      'لم تقم بإضافة أي آية إلى المفضلة بعد.',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    )
                  else
                    ...data.favorites.map(
                      (k) => ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.bookmark_rounded,
                          color: AppTheme.gold,
                        ),
                        title: Text(_formatFavorite(k)),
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

class _MiniStat extends StatelessWidget {
  final Color cardBg;
  final Color textColor;
  final String label;
  final String value;

  const _MiniStat({
    required this.cardBg,
    required this.textColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.65),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
