import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

// ===== أسماء السور =====
const List<Map<String, dynamic>> surahs = [
  {'number': 1, 'name': 'الفاتحة', 'english': 'Al-Fatiha', 'ayahs': 7, 'type': 'مكية'},
  {'number': 2, 'name': 'البقرة', 'english': 'Al-Baqarah', 'ayahs': 286, 'type': 'مدنية'},
  {'number': 3, 'name': 'آل عمران', 'english': 'Ali Imran', 'ayahs': 200, 'type': 'مدنية'},
  {'number': 4, 'name': 'النساء', 'english': 'An-Nisa', 'ayahs': 176, 'type': 'مدنية'},
  {'number': 5, 'name': 'المائدة', 'english': 'Al-Maida', 'ayahs': 120, 'type': 'مدنية'},
  {'number': 6, 'name': 'الأنعام', 'english': 'Al-Anam', 'ayahs': 165, 'type': 'مكية'},
  {'number': 7, 'name': 'الأعراف', 'english': 'Al-Araf', 'ayahs': 206, 'type': 'مكية'},
  {'number': 8, 'name': 'الأنفال', 'english': 'Al-Anfal', 'ayahs': 75, 'type': 'مدنية'},
  {'number': 9, 'name': 'التوبة', 'english': 'At-Tawba', 'ayahs': 129, 'type': 'مدنية'},
  {'number': 10, 'name': 'يونس', 'english': 'Yunus', 'ayahs': 109, 'type': 'مكية'},
  {'number': 11, 'name': 'هود', 'english': 'Hud', 'ayahs': 123, 'type': 'مكية'},
  {'number': 12, 'name': 'يوسف', 'english': 'Yusuf', 'ayahs': 111, 'type': 'مكية'},
  {'number': 13, 'name': 'الرعد', 'english': 'Ar-Rad', 'ayahs': 43, 'type': 'مدنية'},
  {'number': 14, 'name': 'إبراهيم', 'english': 'Ibrahim', 'ayahs': 52, 'type': 'مكية'},
  {'number': 15, 'name': 'الحجر', 'english': 'Al-Hijr', 'ayahs': 99, 'type': 'مكية'},
  {'number': 16, 'name': 'النحل', 'english': 'An-Nahl', 'ayahs': 128, 'type': 'مكية'},
  {'number': 17, 'name': 'الإسراء', 'english': 'Al-Isra', 'ayahs': 111, 'type': 'مكية'},
  {'number': 18, 'name': 'الكهف', 'english': 'Al-Kahf', 'ayahs': 110, 'type': 'مكية'},
  {'number': 19, 'name': 'مريم', 'english': 'Maryam', 'ayahs': 98, 'type': 'مكية'},
  {'number': 20, 'name': 'طه', 'english': 'Taha', 'ayahs': 135, 'type': 'مكية'},
  {'number': 21, 'name': 'الأنبياء', 'english': 'Al-Anbiya', 'ayahs': 112, 'type': 'مكية'},
  {'number': 22, 'name': 'الحج', 'english': 'Al-Hajj', 'ayahs': 78, 'type': 'مدنية'},
  {'number': 23, 'name': 'المؤمنون', 'english': 'Al-Muminun', 'ayahs': 118, 'type': 'مكية'},
  {'number': 24, 'name': 'النور', 'english': 'An-Nur', 'ayahs': 64, 'type': 'مدنية'},
  {'number': 25, 'name': 'الفرقان', 'english': 'Al-Furqan', 'ayahs': 77, 'type': 'مكية'},
  {'number': 26, 'name': 'الشعراء', 'english': 'Ash-Shuara', 'ayahs': 227, 'type': 'مكية'},
  {'number': 27, 'name': 'النمل', 'english': 'An-Naml', 'ayahs': 93, 'type': 'مكية'},
  {'number': 28, 'name': 'القصص', 'english': 'Al-Qasas', 'ayahs': 88, 'type': 'مكية'},
  {'number': 29, 'name': 'العنكبوت', 'english': 'Al-Ankabut', 'ayahs': 69, 'type': 'مكية'},
  {'number': 30, 'name': 'الروم', 'english': 'Ar-Rum', 'ayahs': 60, 'type': 'مكية'},
  {'number': 31, 'name': 'لقمان', 'english': 'Luqman', 'ayahs': 34, 'type': 'مكية'},
  {'number': 32, 'name': 'السجدة', 'english': 'As-Sajda', 'ayahs': 30, 'type': 'مكية'},
  {'number': 33, 'name': 'الأحزاب', 'english': 'Al-Ahzab', 'ayahs': 73, 'type': 'مدنية'},
  {'number': 34, 'name': 'سبأ', 'english': 'Saba', 'ayahs': 54, 'type': 'مكية'},
  {'number': 35, 'name': 'فاطر', 'english': 'Fatir', 'ayahs': 45, 'type': 'مكية'},
  {'number': 36, 'name': 'يس', 'english': 'Ya-Sin', 'ayahs': 83, 'type': 'مكية'},
  {'number': 37, 'name': 'الصافات', 'english': 'As-Saffat', 'ayahs': 182, 'type': 'مكية'},
  {'number': 38, 'name': 'ص', 'english': 'Sad', 'ayahs': 88, 'type': 'مكية'},
  {'number': 39, 'name': 'الزمر', 'english': 'Az-Zumar', 'ayahs': 75, 'type': 'مكية'},
  {'number': 40, 'name': 'غافر', 'english': 'Ghafir', 'ayahs': 85, 'type': 'مكية'},
  {'number': 41, 'name': 'فصلت', 'english': 'Fussilat', 'ayahs': 54, 'type': 'مكية'},
  {'number': 42, 'name': 'الشورى', 'english': 'Ash-Shura', 'ayahs': 53, 'type': 'مكية'},
  {'number': 43, 'name': 'الزخرف', 'english': 'Az-Zukhruf', 'ayahs': 89, 'type': 'مكية'},
  {'number': 44, 'name': 'الدخان', 'english': 'Ad-Dukhan', 'ayahs': 59, 'type': 'مكية'},
  {'number': 45, 'name': 'الجاثية', 'english': 'Al-Jathiya', 'ayahs': 37, 'type': 'مكية'},
  {'number': 46, 'name': 'الأحقاف', 'english': 'Al-Ahqaf', 'ayahs': 35, 'type': 'مكية'},
  {'number': 47, 'name': 'محمد', 'english': 'Muhammad', 'ayahs': 38, 'type': 'مدنية'},
  {'number': 48, 'name': 'الفتح', 'english': 'Al-Fath', 'ayahs': 29, 'type': 'مدنية'},
  {'number': 49, 'name': 'الحجرات', 'english': 'Al-Hujurat', 'ayahs': 18, 'type': 'مدنية'},
  {'number': 50, 'name': 'ق', 'english': 'Qaf', 'ayahs': 45, 'type': 'مكية'},
  {'number': 51, 'name': 'الذاريات', 'english': 'Adh-Dhariyat', 'ayahs': 60, 'type': 'مكية'},
  {'number': 52, 'name': 'الطور', 'english': 'At-Tur', 'ayahs': 49, 'type': 'مكية'},
  {'number': 53, 'name': 'النجم', 'english': 'An-Najm', 'ayahs': 62, 'type': 'مكية'},
  {'number': 54, 'name': 'القمر', 'english': 'Al-Qamar', 'ayahs': 55, 'type': 'مكية'},
  {'number': 55, 'name': 'الرحمن', 'english': 'Ar-Rahman', 'ayahs': 78, 'type': 'مدنية'},
  {'number': 56, 'name': 'الواقعة', 'english': 'Al-Waqia', 'ayahs': 96, 'type': 'مكية'},
  {'number': 57, 'name': 'الحديد', 'english': 'Al-Hadid', 'ayahs': 29, 'type': 'مدنية'},
  {'number': 58, 'name': 'المجادلة', 'english': 'Al-Mujadila', 'ayahs': 22, 'type': 'مدنية'},
  {'number': 59, 'name': 'الحشر', 'english': 'Al-Hashr', 'ayahs': 24, 'type': 'مدنية'},
  {'number': 60, 'name': 'الممتحنة', 'english': 'Al-Mumtahina', 'ayahs': 13, 'type': 'مدنية'},
  {'number': 61, 'name': 'الصف', 'english': 'As-Saff', 'ayahs': 14, 'type': 'مدنية'},
  {'number': 62, 'name': 'الجمعة', 'english': 'Al-Jumua', 'ayahs': 11, 'type': 'مدنية'},
  {'number': 63, 'name': 'المنافقون', 'english': 'Al-Munafiqun', 'ayahs': 11, 'type': 'مدنية'},
  {'number': 64, 'name': 'التغابن', 'english': 'At-Taghabun', 'ayahs': 18, 'type': 'مدنية'},
  {'number': 65, 'name': 'الطلاق', 'english': 'At-Talaq', 'ayahs': 12, 'type': 'مدنية'},
  {'number': 66, 'name': 'التحريم', 'english': 'At-Tahrim', 'ayahs': 12, 'type': 'مدنية'},
  {'number': 67, 'name': 'الملك', 'english': 'Al-Mulk', 'ayahs': 30, 'type': 'مكية'},
  {'number': 68, 'name': 'القلم', 'english': 'Al-Qalam', 'ayahs': 52, 'type': 'مكية'},
  {'number': 69, 'name': 'الحاقة', 'english': 'Al-Haqqa', 'ayahs': 52, 'type': 'مكية'},
  {'number': 70, 'name': 'المعارج', 'english': 'Al-Maarij', 'ayahs': 44, 'type': 'مكية'},
  {'number': 71, 'name': 'نوح', 'english': 'Nuh', 'ayahs': 28, 'type': 'مكية'},
  {'number': 72, 'name': 'الجن', 'english': 'Al-Jinn', 'ayahs': 28, 'type': 'مكية'},
  {'number': 73, 'name': 'المزمل', 'english': 'Al-Muzzammil', 'ayahs': 20, 'type': 'مكية'},
  {'number': 74, 'name': 'المدثر', 'english': 'Al-Muddaththir', 'ayahs': 56, 'type': 'مكية'},
  {'number': 75, 'name': 'القيامة', 'english': 'Al-Qiyama', 'ayahs': 40, 'type': 'مكية'},
  {'number': 76, 'name': 'الإنسان', 'english': 'Al-Insan', 'ayahs': 31, 'type': 'مدنية'},
  {'number': 77, 'name': 'المرسلات', 'english': 'Al-Mursalat', 'ayahs': 50, 'type': 'مكية'},
  {'number': 78, 'name': 'النبأ', 'english': 'An-Naba', 'ayahs': 40, 'type': 'مكية'},
  {'number': 79, 'name': 'النازعات', 'english': 'An-Naziat', 'ayahs': 46, 'type': 'مكية'},
  {'number': 80, 'name': 'عبس', 'english': 'Abasa', 'ayahs': 42, 'type': 'مكية'},
  {'number': 81, 'name': 'التكوير', 'english': 'At-Takwir', 'ayahs': 29, 'type': 'مكية'},
  {'number': 82, 'name': 'الانفطار', 'english': 'Al-Infitar', 'ayahs': 19, 'type': 'مكية'},
  {'number': 83, 'name': 'المطففين', 'english': 'Al-Mutaffifin', 'ayahs': 36, 'type': 'مكية'},
  {'number': 84, 'name': 'الانشقاق', 'english': 'Al-Inshiqaq', 'ayahs': 25, 'type': 'مكية'},
  {'number': 85, 'name': 'البروج', 'english': 'Al-Buruj', 'ayahs': 22, 'type': 'مكية'},
  {'number': 86, 'name': 'الطارق', 'english': 'At-Tariq', 'ayahs': 17, 'type': 'مكية'},
  {'number': 87, 'name': 'الأعلى', 'english': 'Al-Ala', 'ayahs': 19, 'type': 'مكية'},
  {'number': 88, 'name': 'الغاشية', 'english': 'Al-Ghashiya', 'ayahs': 26, 'type': 'مكية'},
  {'number': 89, 'name': 'الفجر', 'english': 'Al-Fajr', 'ayahs': 30, 'type': 'مكية'},
  {'number': 90, 'name': 'البلد', 'english': 'Al-Balad', 'ayahs': 20, 'type': 'مكية'},
  {'number': 91, 'name': 'الشمس', 'english': 'Ash-Shams', 'ayahs': 15, 'type': 'مكية'},
  {'number': 92, 'name': 'الليل', 'english': 'Al-Layl', 'ayahs': 21, 'type': 'مكية'},
  {'number': 93, 'name': 'الضحى', 'english': 'Ad-Duha', 'ayahs': 11, 'type': 'مكية'},
  {'number': 94, 'name': 'الشرح', 'english': 'Ash-Sharh', 'ayahs': 8, 'type': 'مكية'},
  {'number': 95, 'name': 'التين', 'english': 'At-Tin', 'ayahs': 8, 'type': 'مكية'},
  {'number': 96, 'name': 'العلق', 'english': 'Al-Alaq', 'ayahs': 19, 'type': 'مكية'},
  {'number': 97, 'name': 'القدر', 'english': 'Al-Qadr', 'ayahs': 5, 'type': 'مكية'},
  {'number': 98, 'name': 'البينة', 'english': 'Al-Bayyina', 'ayahs': 8, 'type': 'مدنية'},
  {'number': 99, 'name': 'الزلزلة', 'english': 'Az-Zalzala', 'ayahs': 8, 'type': 'مدنية'},
  {'number': 100, 'name': 'العاديات', 'english': 'Al-Adiyat', 'ayahs': 11, 'type': 'مكية'},
  {'number': 101, 'name': 'القارعة', 'english': 'Al-Qaria', 'ayahs': 11, 'type': 'مكية'},
  {'number': 102, 'name': 'التكاثر', 'english': 'At-Takathur', 'ayahs': 8, 'type': 'مكية'},
  {'number': 103, 'name': 'العصر', 'english': 'Al-Asr', 'ayahs': 3, 'type': 'مكية'},
  {'number': 104, 'name': 'الهمزة', 'english': 'Al-Humaza', 'ayahs': 9, 'type': 'مكية'},
  {'number': 105, 'name': 'الفيل', 'english': 'Al-Fil', 'ayahs': 5, 'type': 'مكية'},
  {'number': 106, 'name': 'قريش', 'english': 'Quraysh', 'ayahs': 4, 'type': 'مكية'},
  {'number': 107, 'name': 'الماعون', 'english': 'Al-Maun', 'ayahs': 7, 'type': 'مكية'},
  {'number': 108, 'name': 'الكوثر', 'english': 'Al-Kawthar', 'ayahs': 3, 'type': 'مكية'},
  {'number': 109, 'name': 'الكافرون', 'english': 'Al-Kafirun', 'ayahs': 6, 'type': 'مكية'},
  {'number': 110, 'name': 'النصر', 'english': 'An-Nasr', 'ayahs': 3, 'type': 'مدنية'},
  {'number': 111, 'name': 'المسد', 'english': 'Al-Masad', 'ayahs': 5, 'type': 'مكية'},
  {'number': 112, 'name': 'الإخلاص', 'english': 'Al-Ikhlas', 'ayahs': 4, 'type': 'مكية'},
  {'number': 113, 'name': 'الفلق', 'english': 'Al-Falaq', 'ayahs': 5, 'type': 'مكية'},
  {'number': 114, 'name': 'الناس', 'english': 'An-Nas', 'ayahs': 6, 'type': 'مكية'},
];

// ===== القراء =====
const List<Map<String, String>> reciters = [
  {'name': 'مشاري العفاسي', 'code': 'ar.alafasy'},
  {'name': 'عبدالباسط عبدالصمد', 'code': 'ar.abdulbasitmurattal'},
  {'name': 'سعد الغامدي', 'code': 'ar.aymanswoaid'},
  {'name': 'ماهر المعيقلي', 'code': 'ar.mahermuaiqly'},
];

// ===== جلب الآيات - بدون نت أولاً =====
Future<List> fetchSurahAyahs(int num, String edition) async {
  try {
    String raw = await rootBundle.loadString('assets/quran.json');
    final data = json.decode(raw);
    List surahsData = data['data']['surahs'];
    for (var s in surahsData) {
      if (s['number'] == num) {
        List ayahs = s['ayahs'];
        List result = [];
        for (var a in ayahs) {
          result.add({
            'text': a['text'],
            'numberInSurah': a['numberInSurah'],
            'audio': '',
          });
        }
        return result;
      }
    }
  } catch (_) {}
  try {
    final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num/$edition')).timeout(const Duration(seconds: 10));
    final data = json.decode(res.body);
    if (data['data'] != null && data['data']['ayahs'] != null) {
      return data['data']['ayahs'] as List;
    }
  } catch (_) {}
  throw Exception('تعذر التحميل');
}

void main() {
  runApp(const HifziApp());
}

class HifziApp extends StatefulWidget {
  const HifziApp({super.key});
  @override
  State<HifziApp> createState() => _HifziAppState();
}

class _HifziAppState extends State<HifziApp> {
  bool isDark = false;
  String reciterCode = 'ar.alafasy';
  String reciterName = 'مشاري العفاسي';
  int repeatCount = 3;
  int dailyGoal = 5;
  Set<int> memorized = {};
  Set<int> favorites = {};
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      isDark = p.getBool('dark') ?? false;
      reciterCode = p.getString('reciterCode') ?? 'ar.alafasy';
      reciterName = p.getString('reciterName') ?? 'مشاري العفاسي';
      repeatCount = p.getInt('repeat') ?? 3;
      dailyGoal = p.getInt('goal') ?? 5;
      memorized = (p.getStringList('memorized') ?? []).map((e) => int.parse(e)).toSet();
      favorites = (p.getStringList('fav') ?? []).map((e) => int.parse(e)).toSet();
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('dark', isDark);
    await p.setString('reciterCode', reciterCode);
    await p.setString('reciterName', reciterName);
    await p.setInt('repeat', repeatCount);
    await p.setInt('goal', dailyGoal);
    await p.setStringList('memorized', memorized.map((e) => e.toString()).toList());
    await p.setStringList('fav', favorites.map((e) => e.toString()).toList());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'حفظي',
      theme: ThemeData(
        useMaterial3: true,
        brightness: isDark ? Brightness.dark : Brightness.light,
        colorSchemeSeed: const Color(0xFF1B7A4B),
        fontFamily: 'Cairo',
      ),
      home: Scaffold(
        body: IndexedStack(
          index: currentIndex,
          children: [
            HomePage(memorized: memorized, dailyGoal: dailyGoal, onGoMushaf: () => setState(() => currentIndex = 1)),
            MushafPage(favorites: favorites, memorized: memorized, onFav: (n) { setState(() { favorites.contains(n) ? favorites.remove(n) : favorites.add(n); }); _save(); }, onOpen: (s) => _openSurah(s)),
            HifzPage(memorized: memorized, onToggle: (n) { setState(() { memorized.contains(n) ? memorized.remove(n) : memorized.add(n); }); _save(); }, onOpen: (s) => _openSurah(s)),
            TestsPage(onOpen: (s) => _openSurah(s)),
            SettingsPage(isDark: isDark, onDark: (v) { setState(() => isDark = v); _save(); }, reciterName: reciterName, repeatCount: repeatCount, dailyGoal: dailyGoal, onReciter: (code, name) { setState(() { reciterCode = code; reciterName = name; }); _save(); }, onRepeat: (v) { setState(() => repeatCount = v); _save(); }, onGoal: (v) { setState(() => dailyGoal = v); _save(); }),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (i) => setState(() => currentIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'المصحف'),
            NavigationDestination(icon: Icon(Icons.favorite), label: 'حفظي'),
            NavigationDestination(icon: Icon(Icons.quiz), label: 'الاختبارات'),
            NavigationDestination(icon: Icon(Icons.settings), label: 'الإعدادات'),
          ],
        ),
      ),
    );
  }

  void _openSurah(Map<String, dynamic> s) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SurahDetailPage(surah: s, reciterCode: reciterCode, reciterName: reciterName, repeatCount: repeatCount, isMemorized: memorized.contains(s['number']), onMemorized: () { setState(() { memorized.contains(s['number']) ? memorized.remove(s['number']) : memorized.add(s['number']); }); _save(); })));
  }
}

// ===== الرئيسية =====
class HomePage extends StatelessWidget {
  final Set<int> memorized; final int dailyGoal; final VoidCallback onGoMushaf;
  const HomePage({super.key, required this.memorized, required this.dailyGoal, required this.onGoMushaf});
  @override
  Widget build(BuildContext context) {
    double progress = memorized.length / 114;
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [const CircleAvatar(backgroundColor: Color(0xFF1B7A4B), child: Icon(Icons.book, color: Colors.white)), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('حفظي', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), const Text('رحلتك لحفظ القرآن الكريم')])]),
      const SizedBox(height: 16),
      Card(color: const Color(0xFF1B7A4B), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('هدف اليوم', style: TextStyle(color: Colors.white70)),
        Text('$dailyGoal آيات', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        LinearProgressIndicator(value: progress, backgroundColor: Colors.white24, color: Colors.white),
        const SizedBox(height: 8),
        Text('حفظت ${memorized.length} سورة من 114 - ${(progress * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white)),
      ]))),
      const SizedBox(height: 16),
      const Text('استمر في الحفظ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Card(child: ListTile(leading: const Icon(Icons.menu_book, color: Color(0xFF1B7A4B)), title: const Text('أكمل من المصحف'), subtitle: const Text('افتح أي سورة وابدأ الحفظ الآن - بدون نت'), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onGoMushaf)),
      Card(child: ListTile(leading: const Icon(Icons.quiz, color: Color(0xFF1B7A4B)), title: const Text('اختبر حفظك'), subtitle: const Text('أسئلة تسميع ومراجعة'), trailing: const Icon(Icons.arrow_forward_ios, size: 16))),
      const Padding(padding: EdgeInsets.only(top: 12), child: Text('قال رسول الله ﷺ: "خيركم من تعلم القرآن وعلمه"', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600]))),
    ]));
  }
}

// ===== المصحف =====
class MushafPage extends StatefulWidget {
  final Set<int> favorites; final Set<int> memorized; final Function(int) onFav; final Function(Map<String, dynamic>) onOpen;
  const MushafPage({super.key, required this.favorites, required this.memorized, required this.onFav, required this.onOpen});
  @override
  State<MushafPage> createState() => _MushafPageState();
}
class _MushafPageState extends State<MushafPage> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    var list = surahs.where((s) => q.isEmpty || (s['name'] as String).contains(q) || (s['english'] as String).toLowerCase().contains(q.toLowerCase())).toList();
    return SafeArea(child: Column(children: [
      const Padding(padding: EdgeInsets.all(16), child: Row(children: [Text('المصحف', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), Spacer(), Chip(label: Text('بدون نت ✓'), backgroundColor: Colors.greenAccent)])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'ابحث عن سورة...', border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)))), onChanged: (v) => setState(() => q = v))),
      const SizedBox(height: 10),
      Expanded(child: ListView.builder(itemCount: list.length, itemBuilder: (c, i) {
        var s = list[i];
        bool fav = widget.favorites.contains(s['number']);
        bool mem = widget.memorized.contains(s['number']);
        return Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: ListTile(
          leading: CircleAvatar(child: Text('${s['number']}')),
          title: Text(s['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          subtitle: Text('${s['english']} • ${s['ayahs']} آيات • ${s['type']}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            if (mem) const Icon(Icons.check_circle, color: Colors.green),
            IconButton(icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? Colors.red : null), onPressed: () => widget.onFav(s['number'])),
            const Icon(Icons.arrow_forward_ios, size: 14),
          ]),
          onTap: () => widget.onOpen(s),
        ));
      })),
    ]));
  }
}

// ===== حفظي =====
class HifzPage extends StatelessWidget {
  final Set<int> memorized; final Function(int) onToggle; final Function(Map<String, dynamic>) onOpen;
  const HifzPage({super.key, required this.memorized, required this.onToggle, required this.onOpen});
  @override
  Widget build(BuildContext context) {
    var list = surahs.where((s) => memorized.contains(s['number'])).toList();
    return SafeArea(child: Column(children: [
      const Padding(padding: EdgeInsets.all(16), child: Text('سور حفظتها', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
      if (list.isEmpty) const Expanded(child: Center(child: Text('لم تحفظ أي سورة بعد\nافتح المصحف واضغط ✓ عند الحفظ', textAlign: TextAlign.center))),
      if (list.isNotEmpty) Expanded(child: ListView(children: list.map((s) => Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: ListTile(leading: const Icon(Icons.check_circle, color: Colors.green), title: Text(s['name']), subtitle: Text('${s['ayahs']} آيات'), trailing: const Icon(Icons.arrow_forward_ios, size: 14), onTap: () => onOpen(s)))).toList())),
    ]));
  }
}

// ===== الاختبارات =====
class TestsPage extends StatelessWidget {
  final Function(Map<String, dynamic>) onOpen;
  const TestsPage({super.key, required this.onOpen});
  @override
  Widget build(BuildContext context) {
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('الاختبارات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const Card(child: ListTile(leading: Icon(Icons.lightbulb, color: Colors.amber), title: Text('تسميع عشوائي'), subtitle: Text('أكمل الآية التالية من حفظك'))),
      const Card(child: ListTile(leading: Icon(Icons.timer, color: Colors.blue), title: Text('مراجعة سريعة'), subtitle: Text('راجع آخر 5 سور حفظتها'))),
      const SizedBox(height: 16),
      const Text('ابدأ من سورة قصيرة:', style: TextStyle(fontWeight: FontWeight.bold)),
      ...surahs.where((s) => (s['ayahs'] as int) <= 10).take(10).map((s) => Card(child: ListTile(title: Text(s['name']), trailing: const Icon(Icons.play_arrow), onTap: () => onOpen(s)))),
    ]));
  }
}

// ===== الإعدادات =====
class SettingsPage extends StatelessWidget {
  final bool isDark; final Function(bool) onDark; final String reciterName; final int repeatCount; final int dailyGoal;
  final Function(String, String) onReciter; final Function(int) onRepeat; final Function(int) onGoal;
  const SettingsPage({super.key, required this.isDark, required this.onDark, required this.reciterName, required this.repeatCount, required this.dailyGoal, required this.onReciter, required this.onRepeat, required this.onGoal});
  @override
  Widget build(BuildContext context) {
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('الإعدادات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      SwitchListTile(title: const Text('الوضع الليلي'), value: isDark, onChanged: onDark),
      const Divider(),
      const Text('القارئ', style: TextStyle(fontWeight: FontWeight.bold)),
      ...reciters.map((r) => RadioListTile<String>(title: Text(r['name']!), value: r['code']!, groupValue: reciterName == r['name'] ? r['code'] : null, onChanged: (v) => onReciter(v!, r['name']!))),
      // ملاحظة: RadioListTile أعلاه يعتمد على الاسم، إذا لم يتحدد اختر الأول
      const Divider(),
      const Text('عدد التكرار', style: TextStyle(fontWeight: FontWeight.bold)),
      Wrap(spacing: 8, children: [1, 3, 5, 10].map((n) => ChoiceChip(label: Text('$n'), selected: repeatCount == n, onSelected: (_) => onRepeat(n))).toList()),
      const SizedBox(height: 12),
      const Text('هدف اليوم (آيات)', style: TextStyle(fontWeight: FontWeight.bold)),
      Wrap(spacing: 8, children: [3, 5, 10, 20].map((n) => ChoiceChip(label: Text('$n'), selected: dailyGoal == n, onSelected: (_) => onGoal(n))).toList()),
      const SizedBox(height: 20),
      const Card(child: ListTile(leading: Icon(Icons.wifi_off, color: Colors.green), title: Text('وضع بدون نت'), subtitle: Text('النص يعمل بدون إنترنت. الصوت يحتاج إنترنت.'))),
    ]));
  }
}

// ===== صفحة السورة =====
class SurahDetailPage extends StatefulWidget {
  final Map<String, dynamic> surah; final String reciterCode; final String reciterName; final int repeatCount; final bool isMemorized; final VoidCallback onMemorized;
  const SurahDetailPage({super.key, required this.surah, required this.reciterCode, required this.reciterName, required this.repeatCount, required this.isMemorized, required this.onMemorized});
  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}
class _SurahDetailPageState extends State<SurahDetailPage> {
  late Future<List> _future;
  final AudioPlayer _player = AudioPlayer();
  bool isPlaying = false;
  int currentAyah = -1;
  bool hideText = false;
  int repeat = 1;

  @override
  void initState() {
    super.initState();
    repeat = widget.repeatCount;
    _future = fetchSurahAyahs(widget.surah['number'], widget.reciterCode);
  }
  @override
  void dispose() { _player.dispose(); super.dispose(); }

  Future<void> _playAyah(List ayahs, int index) async {
    try {
      setState(() { currentAyah = index; isPlaying = true; });
      // رابط الصوت من AlQuran Cloud - يحتاج نت فقط للصوت
      int globalNum = 0;
      // حساب الرقم العام تقريباً من رقم السورة والآية - نستخدم API الصوت المباشر
      // نستخدم cdn islamic network: https://cdn.islamic.network/quran/audio/128/ar.alafasy/{global}.mp3
      // لحساب global بدقة نطلب من API إذا توفر، وإلا نستخدم رقم السورة
      String url = '';
      // نستخدم رابط surah كامل كبديل بسيط وموثوق
      url = 'https://cdn.islamic.network/quran/audio-surah/128/${widget.reciterCode}/${widget.surah['number']}.mp3';
      await _player.stop();
      await _player.play(UrlSource(url));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الصوت يحتاج إنترنت')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.surah['name']), actions: [IconButton(icon: Icon(widget.isMemorized ? Icons.check_circle : Icons.check_circle_outline), onPressed: widget.onMemorized), IconButton(icon: Icon(hideText ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hideText = !hideText))]),
      body: FutureBuilder<List>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snap.hasError || !snap.hasData) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('تعذر التحميل'), const SizedBox(height: 10), ElevatedButton(onPressed: () => setState(() => _future = fetchSurahAyahs(widget.surah['number'], widget.reciterCode)), child: const Text('حاول مرة ثانية'))]));
          List ayahs = snap.data!;
          return Column(children: [
            Container(padding: const EdgeInsets.all(12), color: const Color(0xFF1B7A4B).withOpacity(0.1), child: Column(children: [
              Text('استمع - ${widget.reciterName}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ElevatedButton.icon(onPressed: () => _playAyah(ayahs, 0), icon: const Icon(Icons.play_arrow), label: const Text('تشغيل السورة')),
                const SizedBox(width: 8),
                ElevatedButton.icon(onPressed: () async { await _player.stop(); setState(() => isPlaying = false); }, icon: const Icon(Icons.stop), label: const Text('إيقاف')),
              ]),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('كرر: '), ...[1, 3, 5, 10].map((n) => Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: ChoiceChip(label: Text('$n'), selected: repeat == n, onSelected: (_) => setState(() => repeat = n))))]),
            ])),
            Expanded(child: ListView.builder(padding: const EdgeInsets.all(16), itemCount: ayahs.length, itemBuilder: (c, i) {
              var a = ayahs[i];
              bool selected = currentAyah == i;
              return Card(color: selected ? Colors.green.shade50 : null, child: ListTile(
                title: Text(hideText ? '••••••••' : (a['text'] ?? ''), textAlign: TextAlign.right, style: const TextStyle(fontSize: 22, height: 1.8)),
                subtitle: Text('آية ${a['numberInSurah']}'),
                trailing: IconButton(icon: const Icon(Icons.play_circle), onPressed: () => _playAyah(ayahs, i)),
                onTap: () => setState(() => currentAyah = i),
              ));
            })),
          ]);
        },
      ),
    );
  }
}
