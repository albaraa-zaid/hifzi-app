import 'package:flutter/material.dart';
import 'pages/mushaf_list_page.dart';
import 'pages/profile_page.dart';
import 'pages/quizzes_page.dart';
import 'pages/settings_page.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(const HifziApp());
}

class HifziApp extends StatefulWidget {
  const HifziApp({super.key});

  @override
  State<HifziApp> createState() => _HifziAppState();
}

class _HifziAppState extends State<HifziApp> {
  void _refreshApp() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حفظي - Hifzi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(StorageService.fontSize),
      darkTheme: AppTheme.darkTheme(StorageService.fontSize),
      themeMode: StorageService.isDark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HifziHomeShell(onSettingsChanged: _refreshApp),
    );
  }
}

class HifziHomeShell extends StatefulWidget {
  final VoidCallback onSettingsChanged;
  const HifziHomeShell({super.key, required this.onSettingsChanged});

  @override
  State<HifziHomeShell> createState() => _HifziHomeShellState();
}

class _HifziHomeShellState extends State<HifziHomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const MushafListPage(),
      const QuizzesPage(),
      SettingsPage(onChanged: widget.onSettingsChanged),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.gold, width: 1.5)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) => setState(() => _currentIndex = index),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppTheme.darkGreen
              : AppTheme.mushafPaper,
          indicatorColor: AppTheme.primaryGreen,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book, color: AppTheme.lightGold),
              label: 'المصحف',
            ),
            NavigationDestination(
              icon: Icon(Icons.quiz_outlined),
              selectedIcon: Icon(Icons.quiz, color: AppTheme.lightGold),
              label: 'الاختبارات',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings, color: AppTheme.lightGold),
              label: 'الإعدادات',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppTheme.lightGold),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }
}
