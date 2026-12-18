import 'package:flutter/material.dart';
import 'pages/audio_recitation_test_page.dart';
import 'pages/home_page.dart';
import 'pages/mushaf_list_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/quizzes_page.dart';
import 'pages/settings_page.dart';
import 'pages/stats_page.dart';
import 'services/quran_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  await QuranService.loadQuran();
  runApp(const HifziApp());
}

class HifziApp extends StatefulWidget {
  const HifziApp({super.key});

  @override
  State<HifziApp> createState() => _HifziAppState();
}

class _HifziAppState extends State<HifziApp> {
  bool _isDark = StorageService.isDark;
  bool _onboardingDone = StorageService.onboardingDone;

  void _refreshApp() {
    setState(() {
      _isDark = StorageService.isDark;
      _onboardingDone = StorageService.onboardingDone;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حفظي - Hifzi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _onboardingDone
          ? MainShell(onSettingsChanged: _refreshApp)
          : OnboardingPage(onCompleted: _refreshApp),
    );
  }
}

class MainShell extends StatefulWidget {
  final VoidCallback onSettingsChanged;
  const MainShell({super.key, required this.onSettingsChanged});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _openTab(int index) {
    setState(() => _currentIndex = index.clamp(0, 5));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onNavigateTab: _openTab,
        onSettingsChanged: widget.onSettingsChanged,
      ),
      MushafListPage(
        onOpenSettings: () => _openTab(5),
      ),
      const QuizzesPage(),
      const AudioRecitationTestPage(),
      const StatsPage(),
      SettingsPage(
        onSettingsChanged: widget.onSettingsChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'المصحف'),
          NavigationDestination(icon: Icon(Icons.quiz_rounded), label: 'الاختبارات'),
          NavigationDestination(icon: Icon(Icons.mic_rounded), label: 'التسميع'),
          NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'الإحصاءات'),
          NavigationDestination(icon: Icon(Icons.settings_rounded), label: 'الإعدادات'),
        ],
      ),
    );
  }
}
