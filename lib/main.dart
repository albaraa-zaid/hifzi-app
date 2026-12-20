import 'package:flutter/material.dart';
import 'models/surah_model.dart';
import 'pages/home_page.dart';
import 'pages/mushaf_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/quiz_and_recitation_page.dart';
import 'pages/repetition_page.dart';
import 'pages/settings_page.dart';
import 'pages/stats_page.dart';
import 'services/quran_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/hifzi_bottom_nav.dart';
import 'widgets/quran_async_loader.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HifziApp());
}

class HifziApp extends StatefulWidget {
  const HifziApp({super.key});

  @override
  State<HifziApp> createState() => _HifziAppState();
}

class _HifziAppState extends State<HifziApp> {
  bool _loadingBoot = true;
  bool _onboardingDone = false;
  bool _isDark = false;
  double _fontSize = 26.0;
  int _dailyGoal = 5;
  String _reciterId = 'ar.alafasy';
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final done = await StorageService.isOnboardingDone();
    final dark = await StorageService.getDarkMode();
    final font = await StorageService.getFontSize();
    final goal = await StorageService.getDailyGoal();
    final reciter = await StorageService.getReciterId();
    final name = await StorageService.getUserName();

    if (!mounted) return;
    setState(() {
      _onboardingDone = done;
      _isDark = dark;
      _fontSize = font;
      _dailyGoal = goal;
      _reciterId = reciter;
      _userName = name;
      _loadingBoot = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حفظي - Hifzi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: _loadingBoot
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppTheme.gold),
              ),
            )
          : !_onboardingDone
              ? OnboardingPage(onCompleted: _loadPrefs)
              : QuranAsyncLoader(
                  builder: (context, surahs) => HifziShell(
                    surahs: surahs,
                    isDark: _isDark,
                    fontSize: _fontSize,
                    dailyGoal: _dailyGoal,
                    reciterId: _reciterId,
                    userName: _userName,
                    onPrefsChanged: _loadPrefs,
                  ),
                ),
    );
  }
}

class HifziShell extends StatefulWidget {
  final List<Surah> surahs;
  final bool isDark;
  final double fontSize;
  final int dailyGoal;
  final String reciterId;
  final String userName;
  final VoidCallback onPrefsChanged;

  const HifziShell({
    super.key,
    required this.surahs,
    required this.isDark,
    required this.fontSize,
    required this.dailyGoal,
    required this.reciterId,
    required this.userName,
    required this.onPrefsChanged,
  });

  @override
  State<HifziShell> createState() => _HifziShellState();
}

class _HifziShellState extends State<HifziShell> {
  int _tabIndex = 0;
  HomeSummary? _homeSummary;
  StatsData? _statsData;
  int _initialSurah = 1;

  @override
  void initState() {
    super.initState();
    _refreshSummaries();
  }

  Future<void> _refreshSummaries() async {
    final pos = await StorageService.getLastPosition();
    final home = await loadHomeSummary();
    final stats = await loadStatsData();
    if (!mounted) return;
    setState(() {
      _initialSurah = pos.surah;
      _homeSummary = home;
      _statsData = stats;
    });
  }

  void _openRepeat() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => RepetitionPage(
              surahs: widget.surahs,
              initialSurah: _initialSurah,
              reciterId: widget.reciterId,
              isDark: widget.isDark,
              fontSize: widget.fontSize,
              onProgressChanged: _refreshSummaries,
            ),
          ),
        )
        .then((_) => _refreshSummaries());
  }

  void _openQuiz({int tab = 0}) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => QuizAndRecitationPage(
              surahs: widget.surahs,
              initialTab: tab,
              reciterId: widget.reciterId,
              isDark: widget.isDark,
              onProgressChanged: _refreshSummaries,
            ),
          ),
        )
        .then((_) => _refreshSummaries());
  }

  @override
  Widget build(BuildContext context) {
    final home = _homeSummary ??
        HomeSummary(
          userName: widget.userName,
          streak: 0,
          dailyGoal: widget.dailyGoal,
          todaySaved: 0,
          totalSaved: 0,
          favoritesCount: 0,
          lastSurah: _initialSurah,
          lastAyah: 1,
        );

    final stats = _statsData ??
        StatsData(
          totalSaved: 0,
          todaySaved: 0,
          dailyGoal: widget.dailyGoal,
          activeDays: 0,
          streak: 0,
          listeningMinutes: 0,
          last7DaysMinutes: const [0, 0, 0, 0, 0, 0, 0],
          favorites: const [],
          lastQuizScore: 0,
          quizPoints: 0,
        );

    final pages = [
      HomePage(
        surahs: widget.surahs,
        summary: home,
        isDark: widget.isDark,
        onOpenMushaf: () => setState(() => _tabIndex = 1),
        onOpenRepeat: _openRepeat,
        onOpenQuiz: () => _openQuiz(tab: 0),
        onOpenAudioTest: () => _openQuiz(tab: 1),
        onOpenStats: () => setState(() => _tabIndex = 2),
        onRefresh: _refreshSummaries,
      ),
      MushafPage(
        surahs: widget.surahs,
        initialSurahNumber: _initialSurah,
        isDark: widget.isDark,
        fontSize: widget.fontSize,
        reciterId: widget.reciterId,
        onProgressChanged: _refreshSummaries,
      ),
      StatsPage(
        surahs: widget.surahs,
        data: stats,
        isDark: widget.isDark,
        onOpenRepeat: _openRepeat,
        onRefresh: _refreshSummaries,
      ),
      SettingsPage(
        userName: widget.userName,
        isDark: widget.isDark,
        fontSize: widget.fontSize,
        dailyGoal: widget.dailyGoal,
        reciterId: widget.reciterId,
        onSettingsChanged: () {
          widget.onPrefsChanged();
          _refreshSummaries();
        },
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_tabIndex]),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.emerald,
        foregroundColor: Colors.white,
        onPressed: _openRepeat,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      bottomNavigationBar: HifziBottomNav(
        currentIndex: _tabIndex,
        onSelect: (i) {
          setState(() => _tabIndex = i);
          _refreshSummaries();
        },
        onCenterTap: _openRepeat,
        isDark: widget.isDark,
      ),
    );
  }
}
