import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:share_plus/share_plus.dart';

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

const List<Map<String, String>> reciters = [
  {'name': 'مشاري العفاسي', 'code': 'ar.alafasy'},
  {'name': 'عبدالباسط عبدالصمد', 'code': 'ar.abdulbasitmurattal'},
  {'name': 'سعد الغامدي', 'code': 'ar.aymanswoaid'},
  {'name': 'ماهر المعيقلي', 'code': 'ar.mahermuaiqly'},
];

const List<Map<String, dynamic>> themeColors = [
  {'name': 'أخضر', 'color': Color(0xFF1B7A4B)},
  {'name': 'فيروزي', 'color': Color(0xFF009688)},
  {'name': 'أزرق', 'color': Color(0xFF1565C0)},
  {'name': 'بنفسجي', 'color': Color(0xFF7B1FA2)},
  {'name': 'بني', 'color': Color(0xFF6D4C41)},
  {'name': 'ذهبي', 'color': Color(0xFFC9A227)},
];

// الحل الأخير: بدون نت أولاً
Future<List> fetchSurahAyahs(int num, String edition) async {
  try {
    String raw = await rootBundle.loadString('assets/quran.json');
    final data = json.decode(raw);
    List surahsData = data['data']['surahs'];
    for (var s in surahsData) {
      if (s['number'] == num) {
        List ayahs = s['ayahs'];
        List result = [];
        for (var a in ayahs) { result.add({'text': a['text'], 'numberInSurah': a['numberInSurah'], 'audio': ''}); }
        return result;
      }
    }
  } catch (_) {}
  try {
    final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num/$edition')).timeout(const Duration(seconds: 10));
    final data = json.decode(res.body);
    if (data['data'] != null && data['data']['ayahs'] != null) return data['data']['ayahs'] as List;
  } catch (_) {}
  throw Exception('تعذر التحميل');
}

Future<String> fetchTafsir(int surahNum, int ayahNum) async {
  try {
    final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/ayah/$surahNum:$ayahNum/ar.muyassar')).timeout(const Duration(seconds: 8));
    final d = json.decode(res.body); return d['data']['text'] ?? '';
  } catch (_) { return 'التفسير يحتاج إنترنت'; }
}

Future<String> fetchTranslation(int surahNum, int ayahNum) async {
  try {
    final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/ayah/$surahNum:$ayahNum/en.asad')).timeout(const Duration(seconds: 8));
    final d = json.decode(res.body); return d['data']['text'] ?? '';
  } catch (_) { return 'الترجمة تحتاج إنترنت'; }
}

void main() { runApp(const HifziApp()); }

class HifziApp extends StatefulWidget { const HifziApp({super.key}); @override State<HifziApp> createState() => _HifziAppState(); }

class _HifziAppState extends State<HifziApp> {
  bool isDark = false;
  Color themeColor = const Color(0xFF1B7A4B);
  String reciterCode = 'ar.alafasy';
  String reciterName = 'مشاري العفاسي';
  int repeatCount = 3; int dailyGoal = 5; double fontSize = 22;
  Set<int> memorized = {}; Set<int> favorites = {}; Set<String> bookmarks = {};
  int currentIndex = 0; int streakDays = 1; int todayAyahs = 0; int quizScore = 0;

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      isDark = p.getBool('dark') ?? false;
      int c = p.getInt('themeColor') ?? 0xFF1B7A4B; themeColor = Color(c);
      reciterCode = p.getString('reciterCode') ?? 'ar.alafasy';
      reciterName = p.getString('reciterName') ?? 'مشاري العفاسي';
      repeatCount = p.getInt('repeat') ?? 3; dailyGoal = p.getInt('goal') ?? 5; fontSize = p.getDouble('fontSize') ?? 22;
      memorized = (p.getStringList('memorized') ?? []).map((e) => int.parse(e)).toSet();
      favorites = (p.getStringList('fav') ?? []).map((e) => int.parse(e)).toSet();
      bookmarks = (p.getStringList('bookmarks') ?? []).toSet();
      streakDays = p.getInt('streak') ?? 1; todayAyahs = p.getInt('todayAyahs') ?? 0; quizScore = p.getInt('quizScore') ?? 0;
    });
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('dark', isDark); await p.setInt('themeColor', themeColor.value);
    await p.setString('reciterCode', reciterCode); await p.setString('reciterName', reciterName);
    await p.setInt('repeat', repeatCount); await p.setInt('goal', dailyGoal); await p.setDouble('fontSize', fontSize);
    await p.setStringList('memorized', memorized.map((e) => e.toString()).toList());
    await p.setStringList('fav', favorites.map((e) => e.toString()).toList());
    await p.setStringList('bookmarks', bookmarks.toList());
    await p.setInt('streak', streakDays); await p.setInt('todayAyahs', todayAyahs); await p.setInt('quizScore', quizScore);
  }

  void _openSurah(Map<String, dynamic> s) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SurahDetailPage(
      surah: s, reciterCode: reciterCode, reciterName: reciterName, repeatCount: repeatCount, fontSize: fontSize, themeColor: themeColor,
      isMemorized: memorized.contains(s['number']), bookmarks: bookmarks,
      onMemorized: () { setState(() { memorized.contains(s['number']) ? memorized.remove(s['number']) : memorized.add(s['number']); todayAyahs += (s['ayahs'] as int); }); _save(); },
      onBookmark: (key) { setState(() { bookmarks.contains(key) ? bookmarks.remove(key) : bookmarks.add(key); }); _save(); },
      onFontSize: (v) { setState(() => fontSize = v); _save(); },
    )));
  }

  @override Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, title: 'حفظي',
      theme: ThemeData(useMaterial3: true, brightness: isDark ? Brightness.dark : Brightness.light, colorSchemeSeed: themeColor),
      home: Scaffold(
        body: IndexedStack(index: currentIndex, children: [
          HomePage(memorized: memorized, dailyGoal: dailyGoal, streakDays: streakDays, todayAyahs: todayAyahs, quizScore: quizScore, bookmarks: bookmarks, themeColor: themeColor, onGoMushaf: () => setState(() => currentIndex = 1), onGoTests: () => setState(() => currentIndex = 3)),
          MushafPage(favorites: favorites, memorized: memorized, onFav: (n) { setState(() { favorites.contains(n) ? favorites.remove(n) : favorites.add(n); }); _save(); }, onOpen: _openSurah),
          HifzPage(memorized: memorized, bookmarks: bookmarks, onOpen: _openSurah),
          TestsPage(memorized: memorized, quizScore: quizScore, onScore: (v) { setState(() => quizScore += v); _save(); }, onOpen: _openSurah),
          SettingsPage(isDark: isDark, onDark: (v) { setState(() => isDark = v); _save(); }, themeColor: themeColor, onThemeColor: (c) { setState(() => themeColor = c); _save(); }, reciterCode: reciterCode, reciterName: reciterName, repeatCount: repeatCount, dailyGoal: dailyGoal, fontSize: fontSize, onReciter: (code, name) { setState(() { reciterCode = code; reciterName = name; }); _save(); }, onRepeat: (v) { setState(() => repeatCount = v); _save(); }, onGoal: (v) { setState(() => dailyGoal = v); _save(); }, onFontSize: (v) { setState(() => fontSize = v); _save(); }),
        ]),
        bottomNavigationBar: NavigationBar(selectedIndex: currentIndex, onDestinationSelected: (i) => setState(() => currentIndex = i), destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'المصحف'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'حفظي'),
          NavigationDestination(icon: Icon(Icons.quiz), label: 'الاختبارات'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'الإعدادات'),
        ]),
      ),
    );
  }
}

// الرئيسية
class HomePage extends StatelessWidget {
  final Set<int> memorized; final int dailyGoal; final int streakDays; final int todayAyahs; final int quizScore; final Set<String> bookmarks; final Color themeColor; final VoidCallback onGoMushaf; final VoidCallback onGoTests;
  const HomePage({super.key, required this.memorized, required this.dailyGoal, required this.streakDays, required this.todayAyahs, required this.quizScore, required this.bookmarks, required this.themeColor, required this.onGoMushaf, required this.onGoTests});
  @override Widget build(BuildContext context) {
    double progress = memorized.length / 114;
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [CircleAvatar(backgroundColor: themeColor, child: const Icon(Icons.book, color: Colors.white)), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('حفظي', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), const Text('رحلتك لحفظ القرآن الكريم')])]),
      const SizedBox(height: 16),
      Card(color: themeColor, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('هدف اليوم', style: TextStyle(color: Colors.white70)), Text('$dailyGoal آيات', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)), const SizedBox(height: 10), LinearProgressIndicator(value: progress, backgroundColor: Colors.white24, color: Colors.white), const SizedBox(height: 8), Text('حفظت ${memorized.length} سورة من 114 - ${(progress * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white))]))),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [const Icon(Icons.local_fire_department, color: Colors.orange, size: 28), Text('$streakDays يوم', style: const TextStyle(fontWeight: FontWeight.bold)), const Text('سلسلة الحفظ')])))),
        Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [const Icon(Icons.today, color: Colors.blue, size: 28), Text('$todayAyahs آية', style: const TextStyle(fontWeight: FontWeight.bold)), const Text('حفظت اليوم')])))),
        Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [const Icon(Icons.star, color: Colors.amber, size: 28), Text('$quizScore نقطة', style: const TextStyle(fontWeight: FontWeight.bold)), const Text('نقاط الاختبار')])))),
      ]),
      Card(child: ListTile(leading: Icon(Icons.bookmark, color: themeColor), title: const Text('علاماتي المرجعية'), subtitle: Text('${bookmarks.length} آية محفوظة'))),
      Card(child: ListTile(leading: Icon(Icons.menu_book, color: themeColor), title: const Text('أكمل من المصحف'), subtitle: const Text('افتح أي سورة وابدأ الحفظ الآن - بدون نت'), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onGoMushaf)),
      Card(child: ListTile(leading: Icon(Icons.mic, color: themeColor), title: const Text('اختبار التسميع الحر'), subtitle: const Text('اختر السورة ومن آية إلى آية وسمّع بصوتك'), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onGoTests)),
      const Padding(padding: EdgeInsets.only(top: 12), child: Text('قال رسول الله ﷺ: "خيركم من تعلم القرآن وعلمه"', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
    ]));
  }
}

// المصحف
class MushafPage extends StatefulWidget {
  final Set<int> favorites; final Set<int> memorized; final Function(int) onFav; final Function(Map<String, dynamic>) onOpen;
  const MushafPage({super.key, required this.favorites, required this.memorized, required this.onFav, required this.onOpen});
  @override State<MushafPage> createState() => _MushafPageState();
}
class _MushafPageState extends State<MushafPage> {
  String q = ''; String ayahQ = '';
  @override Widget build(BuildContext context) {
    var list = surahs.where((s) => q.isEmpty || (s['name'] as String).contains(q) || (s['english'] as String).toLowerCase().contains(q.toLowerCase())).toList();
    return SafeArea(child: Column(children: [
      const Padding(padding: EdgeInsets.all(16), child: Row(children: [Text('المصحف', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), Spacer(), Chip(label: Text('بدون نت ✓'), backgroundColor: Colors.greenAccent)])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'ابحث عن سورة...', border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)))), onChanged: (v) => setState(() => q = v))),
      Padding(padding: const EdgeInsets.all(16), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'ابحث داخل الآيات (مثال: الرحمن)...', border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)))), onChanged: (v) => setState(() => ayahQ = v))),
      if (ayahQ.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('البحث داخل الآيات: افتح أي سورة وسيتم تظليل الآيات التي تحتوي على "$ayahQ"', style: const TextStyle(color: Colors.grey))),
      const SizedBox(height: 6),
      Expanded(child: ListView.builder(itemCount: list.length, itemBuilder: (c, i) {
        var s = list[i]; bool fav = widget.favorites.contains(s['number']); bool mem = widget.memorized.contains(s['number']);
        return Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: ListTile(leading: CircleAvatar(child: Text('${s['number']}')), title: Text(s['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), subtitle: Text('${s['english']} • ${s['ayahs']} آيات • ${s['type']}'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [if (mem) const Icon(Icons.check_circle, color: Colors.green), IconButton(icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? Colors.red : null), onPressed: () => widget.onFav(s['number'])), const Icon(Icons.arrow_forward_ios, size: 14)]), onTap: () => widget.onOpen(s)));
      })),
    ]));
  }
}

// حفظي
class HifzPage extends StatelessWidget {
  final Set<int> memorized; final Set<String> bookmarks; final Function(Map<String, dynamic>) onOpen;
  const HifzPage({super.key, required this.memorized, required this.bookmarks, required this.onOpen});
  @override Widget build(BuildContext context) {
    var list = surahs.where((s) => memorized.contains(s['number'])).toList();
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('سور حفظتها', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      if (list.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('لم تحفظ أي سورة بعد\nافتح المصحف واضغط ✓ عند الحفظ', textAlign: TextAlign.center))),
      ...list.map((s) => Card(child: ListTile(leading: const Icon(Icons.check_circle, color: Colors.green), title: Text(s['name']), subtitle: Text('${s['ayahs']} آيات'), trailing: const Icon(Icons.arrow_forward_ios, size: 14), onTap: () => onOpen(s)))),
      const SizedBox(height: 16), const Text('علاماتي المرجعية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      if (bookmarks.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('لا توجد علامات بعد - اضغط 🔖 على أي آية لحفظها')),
      ...bookmarks.map((b) => Card(child: ListTile(leading: const Icon(Icons.bookmark, color: Colors.amber), title: Text('سورة $b')))),
    ]));
  }
}

// الاختبارات - أكمل الآية + تسميع حر
class TestsPage extends StatefulWidget {
  final Set<int> memorized; final int quizScore; final Function(int) onScore; final Function(Map<String, dynamic>) onOpen;
  const TestsPage({super.key, required this.memorized, required this.onScore, required this.quizScore, required this.onOpen});
  @override State<TestsPage> createState() => _TestsPageState();
}
class _TestsPageState extends State<TestsPage> {
  String? currentAyah; String? currentSurahName; bool revealed = false; String result = '';
  Future<void> _newQuiz() async {
    var pool = surahs.where((s) => (s['ayahs'] as int) <= 20).toList();
    var s = pool[Random().nextInt(pool.length)];
    var ayahs = await fetchSurahAyahs(s['number'], 'quran-uthmani');
    if (ayahs.isEmpty) return;
    var a = ayahs[Random().nextInt(ayahs.length)];
    setState(() { currentAyah = a['text']; currentSurahName = s['name']; revealed = false; result = ''; });
  }
  @override Widget build(BuildContext context) {
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [const Text('الاختبارات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const Spacer(), Chip(label: Text('نقاطك: ${widget.quizScore}'))]),
      const SizedBox(height: 12),
      Card(color: Colors.green.shade50, child: ListTile(leading: const Icon(Icons.mic, color: Colors.green, size: 32), title: const Text('اختبار التسميع الحر - بصوتك', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('اختر السورة ومن آية إلى آية وكمل الباقي بصوتك'), trailing: const Icon(Icons.arrow_forward_ios), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomVoiceTestPage())))),
      const SizedBox(height: 12),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('تسميع عشوائي - أكمل الآية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        if (currentAyah == null) const Text('اضغط "سؤال جديد" وسيعطيك أول كلمتين فقط، أكمل من حفظك ثم أظهر الآية للتصحيح.'),
        if (currentAyah != null) ...[
          Text('من سورة: $currentSurahName', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Text(revealed ? currentAyah! : '${currentAyah!.split(' ').take(2).join(' ')} ... ... ...', textAlign: TextAlign.right, style: const TextStyle(fontSize: 22, height: 1.8)),
          const SizedBox(height: 10),
          if (!revealed) ElevatedButton(onPressed: () => setState(() => revealed = true), child: const Text('أظهر الآية للتصحيح')),
          if (revealed) Row(children: [
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { widget.onScore(10); setState(() => result = 'أحسنت! +10 نقاط'); }, child: const Text('صح ✓', style: TextStyle(color: Colors.white))),
            const SizedBox(width: 8),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { setState(() => result = 'لا بأس، راجعها مرة ثانية'); }, child: const Text('خطأ ✗', style: TextStyle(color: Colors.white))),
          ]),
          if (result.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(result)),
        ],
        const SizedBox(height: 10),
        ElevatedButton.icon(onPressed: _newQuiz, icon: const Icon(Icons.refresh), label: const Text('سؤال جديد')),
      ]))),
      const SizedBox(height: 12),
      const Text('ابدأ من سورة قصيرة:', style: TextStyle(fontWeight: FontWeight.bold)),
      ...surahs.where((s) => (s['ayahs'] as int) <= 10).take(10).map((s) => Card(child: ListTile(title: Text(s['name']), trailing: const Icon(Icons.play_arrow), onTap: () => widget.onOpen(s)))),
    ]));
  }
}

// اختبار التسميع الحر - اختر السورة ومن آية إلى آية وسمّع بصوتك
class CustomVoiceTestPage extends StatefulWidget { const CustomVoiceTestPage({super.key}); @override State<CustomVoiceTestPage> createState() => _CustomVoiceTestPageState(); }
class _CustomVoiceTestPageState extends State<CustomVoiceTestPage> {
  int surahNum = 2; int fromAyah = 1; int toAyah = 5; String hideMode = 'كامل'; bool started = false; bool revealed = false; List testAyahs = []; bool isRecording = false; String selfResult = '';
  Future<void> _start() async {
    var all = await fetchSurahAyahs(surahNum, 'quran-uthmani');
    var filtered = all.where((a) => a['numberInSurah'] >= fromAyah && a['numberInSurah'] <= toAyah).toList();
    setState(() { testAyahs = filtered; started = true; revealed = false; selfResult = ''; });
  }
  String _displayText(String text) {
    if (hideMode == 'بدون') return text;
    if (hideMode == 'كامل') return '••••••••••••••••';
    var words = text.split(' ');
    if (words.length <= 2) return text;
    return '${words.take(2).join(' ')} •••• ••••';
  }
  @override Widget build(BuildContext context) {
    var surah = surahs.firstWhere((s) => s['number'] == surahNum); int maxAyah = surah['ayahs'];
    return Scaffold(appBar: AppBar(title: const Text('اختبار الحفظ المخصص')), body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('إعداد الاختبار', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 10),
      DropdownButtonFormField<int>(value: surahNum, decoration: const InputDecoration(labelText: 'اختر السورة', border: OutlineInputBorder()), items: surahs.map((s) => DropdownMenuItem<int>(value: s['number'] as int, child: Text('${s['name']} - ${s['ayahs']} آية'))).toList(), onChanged: (v) => setState(() { surahNum = v!; fromAyah = 1; toAyah = 5; started = false; })),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: DropdownButtonFormField<int>(value: fromAyah, decoration: const InputDecoration(labelText: 'من آية', border: OutlineInputBorder()), items: List.generate(maxAyah, (i) => i + 1).map((n) => DropdownMenuItem(value: n, child: Text('آية $n'))).toList(), onChanged: (v) => setState(() => fromAyah = v!))),
        const SizedBox(width: 10),
        Expanded(child: DropdownButtonFormField<int>(value: toAyah.clamp(1, maxAyah), decoration: const InputDecoration(labelText: 'إلى آية', border: OutlineInputBorder()), items: List.generate(maxAyah, (i) => i + 1).map((n) => DropdownMenuItem(value: n, child: Text('آية $n'))).toList(), onChanged: (v) => setState(() => toAyah = v!))),
      ]),
      Padding(padding: const EdgeInsets.only(top: 8), child: Text('سيتم اختبارك من الآيات $fromAyah إلى $toAyah من سورة ${surah['name']} - ${(toAyah - fromAyah + 1).clamp(0, 1000)} آيات', style: const TextStyle(color: Colors.grey))),
      const SizedBox(height: 12), const Text('وضع إخفاء النص', style: TextStyle(fontWeight: FontWeight.bold)),
      Wrap(spacing: 8, children: ['كامل', 'تدريجي', 'بدون'].map((m) => ChoiceChip(label: Text(m), selected: hideMode == m, onSelected: (_) => setState(() => hideMode = m))).toList()),
      const SizedBox(height: 16), ElevatedButton.icon(onPressed: _start, icon: const Icon(Icons.play_arrow), label: const Text('ابدأ الاختبار')),
      if (started) ...[
        const SizedBox(height: 20), const Text('سمّع بصوتك الآن', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 10),
        ...testAyahs.map((a) => Card(child: ListTile(title: Text(revealed ? a['text'] : _displayText(a['text']), textAlign: TextAlign.right, style: const TextStyle(fontSize: 20, height: 1.8)), subtitle: Text('آية ${a['numberInSurah']}')))),
        const SizedBox(height: 12),
        Center(child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: isRecording ? Colors.red : Colors.green, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)), onPressed: () => setState(() => isRecording = !isRecording), icon: Icon(isRecording ? Icons.stop : Icons.mic), label: Text(isRecording ? 'إيقاف التسجيل' : 'اضغط للتسجيل - اقرأ بصوتك'))),
        const SizedBox(height: 16),
        if (!revealed) ElevatedButton(onPressed: () => setState(() => revealed = true), child: const Text('عرض الآيات للمراجعة')),
        if (revealed) ...[
          const Text('التقييم الذاتي - كيف كان تسميعك؟', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8),
          Row(children: [
            Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () => setState(() => selfResult = 'أتقنتها ✓'), child: const Text('أتقنتها ✓', style: TextStyle(color: Colors.white)))),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), onPressed: () => setState(() => selfResult = 'فيها أخطاء بسيطة'), child: const Text('أخطاء بسيطة', style: TextStyle(color: Colors.white)))),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => setState(() => selfResult = 'أحتاج إعادة'), child: const Text('أحتاج إعادة', style: TextStyle(color: Colors.white)))),
          ]),
          if (selfResult.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text('نتيجتك: $selfResult', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ],
    ]));
  }
}

// الإعدادات - استوديو الألوان + كل شيء
class SettingsPage extends StatelessWidget {
  final bool isDark; final Function(bool) onDark; final Color themeColor; final Function(Color) onThemeColor;
  final String reciterCode; final String reciterName; final int repeatCount; final int dailyGoal; final double fontSize;
  final Function(String, String) onReciter; final Function(int) onRepeat; final Function(int) onGoal; final Function(double) onFontSize;
  const SettingsPage({super.key, required this.isDark, required this.onDark, required this.themeColor, required this.onThemeColor, required this.reciterCode, required this.reciterName, required this.repeatCount, required this.dailyGoal, required this.fontSize, required this.onReciter, required this.onRepeat, required this.onGoal, required this.onFontSize});
  @override Widget build(BuildContext context) {
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('الإعدادات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      SwitchListTile(title: const Text('الوضع الليلي'), value: isDark, onChanged: onDark),
      const Divider(), const Text('استوديو الألوان', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Wrap(spacing: 12, runSpacing: 8, children: themeColors.map((c) {
        Color col = c['color'] as Color; bool sel = themeColor.value == col.value;
        return GestureDetector(onTap: () => onThemeColor(col), child: Column(children: [CircleAvatar(backgroundColor: col, radius: 26, child: sel ? const Icon(Icons.check, color: Colors.white) : null), const SizedBox(height: 4), Text(c['name'] as String)]));
      }).toList()),
      const Divider(), const Text('القارئ', style: TextStyle(fontWeight: FontWeight.bold)),
      ...reciters.map((r) => RadioListTile<String>(title: Text(r['name']!), value: r['code']!, groupValue: reciterCode, onChanged: (v) => onReciter(v!, r['name']!))),
      const Divider(), const Text('عدد التكرار', style: TextStyle(fontWeight: FontWeight.bold)),
      Wrap(spacing: 8, children: [1, 3, 5, 10].map((n) => ChoiceChip(label: Text('$n'), selected: repeatCount == n, onSelected: (_) => onRepeat(n))).toList()),
      const SizedBox(height: 12), const Text('هدف اليوم (آيات)', style: TextStyle(fontWeight: FontWeight.bold)),
      Wrap(spacing: 8, children: [3, 5, 10, 20].map((n) => ChoiceChip(label: Text('$n'), selected: dailyGoal == n, onSelected: (_) => onGoal(n))).toList()),
      const SizedBox(height: 12), Text('حجم الخط: ${fontSize.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
      Slider(min: 16, max: 32, value: fontSize, onChanged: onFontSize),
      const Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textAlign: TextAlign.center, style: TextStyle(fontSize: 20)),
      const SizedBox(height: 12),
      const Card(child: ListTile(leading: Icon(Icons.wifi_off, color: Colors.green), title: Text('وضع بدون نت'), subtitle: Text('النص يعمل بدون إنترنت. الصوت والتفسير والترجمة يحتاجون إنترنت.'))),
    ]));
  }
}

// صفحة السورة
class SurahDetailPage extends StatefulWidget {
  final Map<String, dynamic> surah; final String reciterCode; final String reciterName; final int repeatCount; final double fontSize; final Color themeColor; final bool isMemorized; final Set<String> bookmarks;
  final VoidCallback onMemorized; final Function(String) onBookmark; final Function(double) onFontSize;
  const SurahDetailPage({super.key, required this.surah, required this.reciterCode, required this.reciterName, required this.repeatCount, required this.fontSize, required this.themeColor, required this.isMemorized, required this.bookmarks, required this.onMemorized, required this.onBookmark, required this.onFontSize});
  @override State<SurahDetailPage> createState() => _SurahDetailPageState();
}
class _SurahDetailPageState extends State<SurahDetailPage> {
  late Future<List> _future; final AudioPlayer _player = AudioPlayer();
  bool isPlaying = false; int currentAyah = -1; bool hideText = false; bool showTafsir = false; bool showTranslation = false;
  late int repeat; late double fontSize;
  @override void initState() { super.initState(); repeat = widget.repeatCount; fontSize = widget.fontSize; _future = fetchSurahAyahs(widget.surah['number'], widget.reciterCode); }
  @override void dispose() { _player.dispose(); super.dispose(); }
  Future<void> _playSurah() async {
    try { await _player.stop(); await _player.play(UrlSource('https://cdn.islamic.network/quran/audio-surah/128/${widget.reciterCode}/${widget.surah['number']}.mp3')); setState(() => isPlaying = true); }
    catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الصوت يحتاج إنترنت'))); }
  }
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(widget.surah['name']), actions: [IconButton(icon: Icon(widget.isMemorized ? Icons.check_circle : Icons.check_circle_outline), onPressed: widget.onMemorized, tooltip: 'تم الحفظ'), IconButton(icon: Icon(hideText ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hideText = !hideText), tooltip: 'إخفاء النص للتسميع')]),
      body: FutureBuilder<List>(future: _future, builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError || !snap.hasData) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('تعذر التحميل'), const SizedBox(height: 10), ElevatedButton(onPressed: () => setState(() => _future = fetchSurahAyahs(widget.surah['number'], widget.reciterCode)), child: const Text('حاول مرة ثانية'))]));
        List ayahs = snap.data!;
        return Column(children: [
          Container(padding: const EdgeInsets.all(12), color: widget.themeColor.withOpacity(0.1), child: Column(children: [
            Text('استمع - ${widget.reciterName}', style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [ElevatedButton.icon(onPressed: _playSurah, icon: const Icon(Icons.play_arrow), label: const Text('تشغيل السورة')), const SizedBox(width: 8), ElevatedButton.icon(onPressed: () async { await _player.stop(); setState(() => isPlaying = false); }, icon: const Icon(Icons.stop), label: const Text('إيقاف'))]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('كرر: '), ...[1, 3, 5, 10].map((n) => Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: ChoiceChip(label: Text('$n'), selected: repeat == n, onSelected: (_) => setState(() => repeat = n))))]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [IconButton(icon: const Icon(Icons.text_increase), onPressed: () { setState(() => fontSize += 2); widget.onFontSize(fontSize); }), IconButton(icon: const Icon(Icons.text_decrease), onPressed: () { setState(() => fontSize -= 2); widget.onFontSize(fontSize); }), FilterChip(label: const Text('التفسير'), selected: showTafsir, onSelected: (v) => setState(() => showTafsir = v)), const SizedBox(width: 6), FilterChip(label: const Text('الترجمة'), selected: showTranslation, onSelected: (v) => setState(() => showTranslation = v))]),
          ])),
          Expanded(child: ListView.builder(padding: const EdgeInsets.all(16), itemCount: ayahs.length, itemBuilder: (c, i) {
            var a = ayahs[i]; bool selected = currentAyah == i; String bKey = '${widget.surah['number']}:${a['numberInSurah']}'; bool isBookmarked = widget.bookmarks.contains(bKey);
            return Card(color: selected ? Colors.green.shade50 : null, child: Padding(padding: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ListTile(title: Text(hideText ? '••••••••••••' : (a['text'] ?? ''), textAlign: TextAlign.right, style: TextStyle(fontSize: fontSize, height: 1.9)), subtitle: Text('آية ${a['numberInSurah']}'), onTap: () => setState(() => currentAyah = i)),
              if (showTafsir) FutureBuilder<String>(future: fetchTafsir(widget.surah['number'], a['numberInSurah']), builder: (cc, ss) => Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('التفسير: ${ss.data ?? '...'}', style: TextStyle(fontSize: 14, color: Colors.grey[700])))),
              if (showTranslation) FutureBuilder<String>(future: fetchTranslation(widget.surah['number'], a['numberInSurah']), builder: (cc, ss) => Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('Translation: ${ss.data ?? '...'}', style: const TextStyle(fontSize: 13, color: Colors.blueGrey)))),
              Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border, color: isBookmarked ? Colors.amber : null), onPressed: () => widget.onBookmark(bKey), tooltip: 'علامة مرجعية'), IconButton(icon: const Icon(Icons.copy), onPressed: () { Clipboard.setData(ClipboardData(text: a['text'])); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ الآية'))); }), IconButton(icon: const Icon(Icons.share), onPressed: () => Share.share('${a['text']}\n- سورة ${widget.surah['name']} آية ${a['numberInSurah']}')), IconButton(icon: const Icon(Icons.play_circle), onPressed: _playSurah)]),
            ])));
          })),
        ]);
      }),
    );
  }
}
