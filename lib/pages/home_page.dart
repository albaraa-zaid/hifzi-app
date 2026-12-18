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

    final surahTitle = lastSurah > 0 && _surahs.isNotEmpty
        ? _surahs
            .firstWhere(
              (s) => s.number == lastSurah,
              orElse: () => _surahs.first,
            )
            .name
        : 'لم تبدأ بعد';

    return Scaffold(
      appBar: AppBar(
        title: const Text('حفظي - Hifzi'),
        actions: [
          IconButton(
            tooltip: 'الوضع الليلي/النهاري',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () async {
              await StorageService.setIsDark(!isDark);
              widget.onSettingsChanged?.call();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // بطاقة الترحيب والمتابعة
          Container(
            padding: const EdgeInsets.all(18),
            decoration: AppTheme.ornateFrame(isDark: isDark),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'مرحباً بك في حفظي',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.gold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  lastSurah > 0
                      ? 'آخر قراءة: $surahTitle (الآيات ${StorageService.fromAyah} - ${StorageService.toAyah})'
                      : 'ابدأ أول جلسة قراءة أو حفظ من المصحف الشريف.',
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: _continueReading,
                  icon: const Icon(Icons.menu_book_rounded),
                  label: Text(lastSurah > 0 ? 'متابعة القراءة' : 'فتح المصحف'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // مؤشرات حقيقية تبدأ من الصفر
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _StatTile(
                title: 'الآيات المحفوظة',
                value: '$memorizedCount',
                icon: Icons.bookmark_added_rounded,
                isDark: isDark,
              ),
              _StatTile(
                title: 'النقاط',
                value: '$points',
                icon: Icons.stars_rounded,
                isDark: isDark,
              ),
              _StatTile(
                title: 'أيام المواظبة',
                value: '$streak',
                icon: Icons.local_fire_department_rounded,
                isDark: isDark,
              ),
              _StatTile(
                title: 'دقائق الاستماع',
                value: '$minutes',
                icon: Icons.headphones_rounded,
                isDark: isDark,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // وصول سريع للأقسام
          const Text(
            'الوصول السريع',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _QuickActionChip(
                label: 'المصحف',
                icon: Icons.menu_book,
                onTap: () => widget.onNavigateTab?.call(1),
              ),
              _QuickActionChip(
                label: 'الاختبارات',
                icon: Icons.quiz,
                onTap: () => widget.onNavigateTab?.call(2),
              ),
              _QuickActionChip(
                label: 'التسميع الصوتي',
                icon: Icons.mic,
                onTap: () => widget.onNavigateTab?.call(3),
              ),
              _QuickActionChip(
                label: 'الإحصاءات',
                icon: Icons.bar_chart,
                onTap: () => widget.onNavigateTab?.call(4),
              ),
              _QuickActionChip(
                label: 'الإعدادات',
                icon: Icons.settings,
                onTap: () => widget.onNavigateTab?.call(5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool isDark;

  const _StatTile({
    required this.title,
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
          Icon(icon, color: AppTheme.gold, size: 26),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppTheme.gold),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
