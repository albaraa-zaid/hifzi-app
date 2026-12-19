import 'package:flutter/material.dart';
import '../models/surah_model.dart';
import '../services/quran_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'surah_view_page.dart';

class HomePage extends StatefulWidget {
  final void Function(int tabIndex)? onNavigateTab;
  final VoidCallback? onSettingsChanged;

  const HomePage({
    super.key,
    this.onNavigateTab,
    this.onSettingsChanged,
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
    final surahs = await QuranService.loadQuran();
    if (!mounted) return;
    setState(() => _surahs = surahs);
  }

  Future<void> _continueReading() async {
    final surahNum = StorageService.lastSurah > 0 ? StorageService.lastSurah : 1;
    final surah = _surahs.isNotEmpty
        ? _surahs.firstWhere(
            (s) => s.number == surahNum,
            orElse: () => _surahs.first,
          )
        : null;

    if (surah == null) {
      widget.onNavigateTab?.call(1);
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SurahViewPage(
          surah: surah,
          onSettingsChanged: widget.onSettingsChanged,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final memorizedCount = StorageService.memorizedAyahs.length;
    final points = StorageService.points;
    final streak = StorageService.streak;
    final minutes = StorageService.listeningMinutes;
    final lastSurah = StorageService.lastSurah;

    final currentSurah = lastSurah > 0 && _surahs.isNotEmpty
        ? _surahs.firstWhere(
            (s) => s.number == lastSurah,
            orElse: () => _surahs.first,
          )
        : (_surahs.isNotEmpty ? _surahs.first : null);

    final surahTitle = currentSurah?.name ?? 'سُورَةُ ٱلْفَاتِحَةِ';
    final totalAyahsInSurah = currentSurah?.ayahs.length ?? 7;
    final currentAyah = StorageService.toAyah > 0 ? StorageService.toAyah : 1;
    final surahProgress = (currentAyah / totalAyahsInSurah).clamp(0.0, 1.0);

    // نسبة هدف اليوم (مثلاً 10 آيات يومياً كهدف افتراضي)
    const dailyGoalTarget = 10;
    final dailyProgress = ((memorizedCount % dailyGoalTarget == 0 && memorizedCount > 0)
            ? 1.0
            : (memorizedCount % dailyGoalTarget) / dailyGoalTarget)
        .clamp(0.0, 1.0);
    final percentInt = (dailyProgress * 100).round();

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            // 1. الهيدر المنحني المزخرف + البطاقة المتداخلة
            Stack(
              clipBehavior: Clip.none,
              children: [
                IslamicCurvedHeader(
                  height: 215,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // أيقونة الشعار المصغرة
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.gold.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppTheme.gold.withValues(alpha: 0.6),
                                ),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                color: AppTheme.lightGold,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'السلام عليكم ورحمة الله',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'رحلتك المباركة مع كتاب الله',
                                    style: TextStyle(
                                      color: AppTheme.lightGold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // شارة أيام المواظبة
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppTheme.gold.withValues(alpha: 0.6),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: AppTheme.lightGold,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$streak يوم',
                                    style: const TextStyle(
                                      color: AppTheme.lightGold,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            // زر الوضع الليلي
                            IconButton(
                              icon: Icon(
                                isDark ? Icons.light_mode : Icons.dark_mode,
                                color: AppTheme.lightGold,
                              ),
                              onPressed: () async {
                                await StorageService.setIsDark(!isDark);
                                widget.onSettingsChanged?.call();
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // بطاقة هدف اليوم المتداخلة مع أسفل الهيدر
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 125, 16, 0),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: AppTheme.ornateFrame(isDark: isDark),
                    child: Row(
                      children: [
                        // مؤشر التقدم الدائري الذهبي
                        SizedBox(
                          width: 74,
                          height: 74,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 74,
                                height: 74,
                                child: CircularProgressIndicator(
                                  value: dailyProgress == 0 ? 0.08 : dailyProgress,
                                  strokeWidth: 7,
                                  backgroundColor: AppTheme.gold.withValues(alpha: 0.18),
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    AppTheme.gold,
                                  ),
                                ),
                              ),
                              Text(
                                '$percentInt%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppTheme.gold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'هدف الحفظ اليومي',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.gold.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$points نقطة',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.gold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'حفظت $memorizedCount آية • استماع $minutes دقيقة',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 36,
                                child: ElevatedButton.icon(
                                  onPressed: _continueReading,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryGreen,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(Icons.auto_awesome, size: 16, color: AppTheme.lightGold),
                                  label: const Text(
                                    'أكمل الحفظ',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 2. البطاقة الخضراء الداكنة: متابعة الحفظ
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: _continueReading,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.emeraldCardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.gold.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'متابعة الحفظ والقراءة',
                              style: TextStyle(
                                color: AppTheme.lightGold,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppTheme.goldGradient,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: AppTheme.darkGreen,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        surahTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        lastSurah > 0
                            ? 'الآيات ${StorageService.fromAyah} إلى ${StorageService.toAyah} • من أصل $totalAyahsInSurah آية'
                            : 'ابدأ رحلة الحفظ من فاتحة الكتاب',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: surahProgress,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.15),
                          valueColor: const AlwaysStoppedAnimation(AppTheme.lightGold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 3. بطاقتا المراجعة والتسميع المتجاورتان
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _FeatureActionCard(
                      title: 'اختبارات الحفظ',
                      subtitle: 'اختبر تثبيت الآيات',
                      icon: Icons.quiz_rounded,
                      isDark: isDark,
                      onTap: () => widget.onNavigateTab?.call(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _FeatureActionCard(
                      title: 'التسميع الصوتي',
                      subtitle: 'سمّع وراجع تلاوتك',
                      icon: Icons.mic_rounded,
                      isDark: isDark,
                      onTap: () => widget.onNavigateTab?.call(3),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // 4. الأدوات السريعة الدائرية
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الأدوات السريعة',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _CircleToolItem(
                        label: 'المصحف',
                        icon: Icons.menu_book_rounded,
                        isDark: isDark,
                        onTap: () => widget.onNavigateTab?.call(1),
                      ),
                      _CircleToolItem(
                        label: 'الاختبارات',
                        icon: Icons.fact_check_rounded,
                        isDark: isDark,
                        onTap: () => widget.onNavigateTab?.call(2),
                      ),
                      _CircleToolItem(
                        label: 'التسميع',
                        icon: Icons.record_voice_over_rounded,
                        isDark: isDark,
                        onTap: () => widget.onNavigateTab?.call(3),
                      ),
                      _CircleToolItem(
                        label: 'الإحصاءات',
                        icon: Icons.insights_rounded,
                        isDark: isDark,
                        onTap: () => widget.onNavigateTab?.call(4),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // 5. بطاقة الحديث الشريف التحفيزية في الأسفل
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
