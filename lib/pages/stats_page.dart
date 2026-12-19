import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final memorizedCount = StorageService.memorizedAyahs.length;
    final points = StorageService.points;
    final streak = StorageService.streakDays;
    final activeDays = StorageService.activeDaysCount;
    final minutes = StorageService.listeningMinutes;
    final lastQuiz = StorageService.lastQuizScore;
    final openedSurahs = StorageService.openedSurahs.length;
    final dailyGoal = StorageService.dailyGoal;
    final goalProgress = (memorizedCount / (dailyGoal == 0 ? 1 : dailyGoal))
        .clamp(0.0, 1.0);

    final last7Days = StorageService.getLast7DaysActivity();
    final maxPoints = last7Days.fold<int>(
      1,
      (prev, entry) {
        final p = (entry['points'] as int?) ?? 0;
        return p > prev ? p : prev;
      },
    );

    return Scaffold(
      appBar: AppBar(title: const Text('الإحصاءات الحقيقية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'تقدم الهدف اليومي',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: goalProgress,
                  minHeight: 10,
                  color: AppTheme.gold,
                  backgroundColor: AppTheme.gold.withValues(alpha: 0.2),
                ),
                const SizedBox(height: 8),
                Text('$memorizedCount / $dailyGoal آية محفوظة'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _Card(label: 'الآيات المحفوظة', value: '$memorizedCount', isDark: isDark),
              _Card(label: 'النقاط', value: '$points', isDark: isDark),
              _Card(label: 'أيام المواظبة', value: '$streak', isDark: isDark),
              _Card(label: 'الأيام النشطة', value: '$activeDays', isDark: isDark),
              _Card(label: 'دقائق الاستماع', value: '$minutes', isDark: isDark),
              _Card(label: 'آخر اختبار', value: '$lastQuiz%', isDark: isDark),
            ],
          ),
          const SizedBox(height: 14),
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
                      'نشاط آخر 7 أيام',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      'السور المفتوحة: $openedSurahs / 114',
                      style: const TextStyle(color: AppTheme.gold, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 150,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: last7Days.map((entry) {
                      final int dayPoints = (entry['points'] as int?) ?? 0;
                      final int dayQuiz = (entry['quiz'] as int?) ?? 0;
                      final String dayLabel = (entry['day'] ?? '').toString();
                      final double ratio = (dayPoints / maxPoints).clamp(0.05, 1.0);

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '$dayPoints',
                            style: const TextStyle(fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 20,
                            height: 85 * ratio,
                            decoration: BoxDecoration(
                              color: AppTheme.gold,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dayLabel,
                            style: const TextStyle(fontSize: 12),
                          ),
                          Text(
                            'ق:$dayQuiz',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _Card({
    required this.label,
    required this.value,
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
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
