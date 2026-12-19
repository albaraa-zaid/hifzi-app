import 'package:flutter/material.dart';
import '../services/reciters_data.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class OnboardingPage extends StatefulWidget {
  final VoidCallback onFinished;
  const OnboardingPage({super.key, required this.onFinished});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _page = 0;
  late String _reciterCode;
  int _dailyGoal = 10;

  @override
  void initState() {
    super.initState();
    _reciterCode = StorageService.reciterCode;
    _dailyGoal = StorageService.dailyGoalAyahs;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    await StorageService.setReciterCode(_reciterCode);
    await StorageService.setDailyGoalAyahs(_dailyGoal);
    await StorageService.setOnboardingDone(true);
    widget.onFinished();
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Column(
        children: [
          IslamicCurvedHeader(
            title: 'حفظي • Hifzi',
            subtitle: 'رفيقك اليومي للحفظ والمراجعة والتدبر',
            trailing: TextButton(
              onPressed: _complete,
              child: const Text('تخطي', style: TextStyle(color: AppTheme.lightGold)),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                _slide(
                  isDark: isDark,
                  icon: Icons.auto_stories,
                  title: 'مصحف متصل بإطار ذهبي',
                  body: 'اقرأ السور في صفحة متصلة، واستمع للتلاوة، وراجع التفسير الميسر والترجمة دون تشتيت.',
                  dark: true,
                ),
                _slide(
                  isDark: isDark,
                  icon: Icons.repeat_rounded,
                  title: 'تكرار ذكي واختبارات حقيقية',
                  body: 'اضبط دورات التكرار وسرعة القراءة، واختبر حفظك مع تتبع حقيقي يبدأ من الصفر.',
                  child: DropdownButtonFormField<int>(
                    initialValue: _dailyGoal,
                    decoration: InputDecoration(
                      labelText: 'الهدف اليومي (آيات)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: [3, 5, 10, 15, 20, 30]
                        .map((g) => DropdownMenuItem(value: g, child: Text('$g آيات يومياً')))
                        .toList(),
                    onChanged: (v) { if (v != null) setState(() => _dailyGoal = v); },
                  ),
                ),
                _slide(
                  isDark: isDark,
                  icon: Icons.headphones_rounded,
                  title: 'اختر قارئك المفضل',
                  body: 'يمكنك تحميل السور للاستماع دون اتصال أو تغيير القارئ في أي وقت من الإعدادات.',
                  child: DropdownButtonFormField<String>(
                    initialValue: _reciterCode,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'القارئ',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: kReciters
                        .map((r) => DropdownMenuItem(value: r.code, child: Text('${r.name} • ${r.narration}')))
                        .toList(),
                    onChanged: (v) { if (v != null) setState(() => _reciterCode = v); },
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Row(
                children: [
                  Row(
                    children: List.generate(3, (i) {
                      final active = _page == i;
                      return Container(
                        margin: const EdgeInsets.only(left: 6),
                        width: active ? 22 : 8, height: 8,
                        decoration: BoxDecoration(
                          color: active ? AppTheme.gold : AppTheme.gold.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_page < 2) {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOut,
                        );
                      } else {
                        _complete();
                      }
                    },
                    icon: Icon(_page < 2 ? Icons.arrow_back : Icons.check),
                    label: Text(_page < 2 ? 'التالي' : 'ابدأ الحفظ'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slide({
    required bool isDark,
    required IconData icon,
    required String title,
    required String body,
    Widget? child,
    bool dark = false,
  }) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: dark ? AppTheme.emeraldCardDecoration : AppTheme.ornateFrame(isDark: isDark),
          child: Column(
            children: [
              Icon(icon, size: 54, color: dark ? AppTheme.lightGold : AppTheme.gold),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21, fontWeight: FontWeight.bold,
                  color: dark ? Colors.white : AppTheme.primaryGreen,
                ),
              ),
              const GoldOrnamentDivider(),
              Text(
                body,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, height: 1.7, color: dark ? Colors.white70 : null),
              ),
              if (child != null) ...[const SizedBox(height: 18), child],
            ],
          ),
        ),
      ],
    );
  }
}
