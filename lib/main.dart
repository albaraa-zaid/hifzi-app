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

  Object? initError;
  try {
    await StorageService.init();
  } catch (e) {
    initError = e;
  }

  if (initError != null) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'تعذر تهيئة بيانات التطبيق:\n$initError',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }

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
  bool _quranReady = false;
  String? _quranError;

  @override
  void initState() {
    super.initState();
    _loadQuranInBackground();
  }

  Future<void> _loadQuranInBackground() async {
    try {
      await QuranService.loadQuran();
      if (!mounted) return;
      setState(() => _quranReady = true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _quranError = e.toString();
        _quranReady = true;
      });
    }
  }

  void _refreshApp() {
    setState(() {
      _isDark = StorageService.isDark;
      _onboardingDone = StorageService.onboardingDone;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget homeWidget;
    if (!_quranReady) {
      homeWidget = const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.gold),
        ),
      );
    } else if (_quranError != null && !_onboardingDone) {
      homeWidget = OnboardingPage(onFinished: _refreshApp);
    } else {
      homeWidget = _onboardingDone
          ? MainShell(onSettingsChanged: _refreshApp)
          : OnboardingPage(onFinished: _refreshApp);
    }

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
      home: homeWidget,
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

  int get _navBarIndex {
    if (_currentIndex == 0) return 0; // الرئيسية
    if (_currentIndex == 1) return 1; // المصحف
    if (_currentIndex == 4) return 2; // الإحصاءات
    if (_currentIndex == 5) return 3; // الإعدادات
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppTheme.gold.withValues(alpha: 0.35),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: NavigationBar(
          height: 68,
          selectedIndex: _navBarIndex,
          onDestinationSelected: (navIndex) {
            if (navIndex == 0) _openTab(0); // الرئيسية
            if (navIndex == 1) _openTab(1); // المصحف
            if (navIndex == 2) _openTab(4); // الإحصاءات
            if (navIndex == 3) _openTab(5); // الإعدادات
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: AppTheme.primaryGreen),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded, color: AppTheme.primaryGreen),
              label: 'المصحف',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart_rounded, color: AppTheme.primaryGreen),
              label: 'الإحصاءات',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded, color: AppTheme.primaryGreen),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}
