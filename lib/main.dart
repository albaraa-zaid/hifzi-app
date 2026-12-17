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
  {'name': 'مشاري راشد العفاسي', 'code': 'ar.alafasy'},
  {'name': 'عبدالرحمن السديس', 'code': 'ar.abdulbasitmurattal'},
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

Future<List> fetchSurahAyahs(int num, String edition) async {
  try {
    String raw = await rootBundle.loadString('assets/quran.json');
    final data = json.decode(raw);
    List d = data['data']['surahs'];
    for (var s in d) {
      if (s['number'] == num) {
        List r = [];
        for (var a in s['ayahs']) { r.add({'text': a['text'], 'numberInSurah': a['numberInSurah'], 'audio': ''}); }
        return r;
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
Future<String> fetchTafsir(int sn, int an) async {
  try {
    final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/ayah/$sn:$an/ar.muyassar')).timeout(const Duration(seconds: 8));
    return json.decode(res.body)['data']['text'] ?? '';
  } catch (_) { return 'التفسير يحتاج إنترنت'; }
}

void main() { runApp(const HifziApp()); }
class HifziApp extends StatefulWidget { const HifziApp({super.key}); @override State<HifziApp> createState() => _HifziAppState(); }
class _HifziAppState extends State<HifziApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  bool isDark = false; Color themeColor = const Color(0xFF1B7A4B);
  String reciterCode = 'ar.alafasy'; String reciterName = 'مشاري راشد العفاسي';
  int repeatCount = 3; int dailyGoal = 5; double fontSize = 22;
  Set<int> memorized = {18}; Set<int> favorites = {}; Set<String> bookmarks = {'2:255', '67:15'};
  int currentIndex = 0; int streakDays = 12; int todayAyahs = 247; int quizScore = 1250; int totalAyahsMemorized = 247;
  String userName = '';
  bool _askedName = false;

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      isDark = p.getBool('dark') ?? false;
      themeColor = Color(p.getInt('themeColor') ?? 0xFF1B7A4B);
      reciterCode = p.getString('reciterCode') ?? 'ar.alafasy';
      reciterName = p.getString('reciterName') ?? 'مشاري راشد العفاسي';
      repeatCount = p.getInt('repeat') ?? 3; dailyGoal = p.getInt('goal') ?? 5; fontSize = p.getDouble('fontSize') ?? 22;
      memorized = (p.getStringList('memorized') ?? ['18']).map((e) => int.parse(e)).toSet();
      favorites = (p.getStringList('fav') ?? []).map((e) => int.parse(e)).toSet();
      bookmarks = (p.getStringList('bookmarks') ?? ['2:255', '67:15']).toSet();
      quizScore = p.getInt('quizScore') ?? 1250;
      userName = p.getString('userName') ?? '';
      _askedName = p.getBool('askedName') ?? false;
    });
    if (!_askedName) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _askName(firstTime: true));
    }
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('dark', isDark); await p.setInt('themeColor', themeColor.value);
    await p.setString('reciterCode', reciterCode); await p.setString('reciterName', reciterName);
    await p.setInt('repeat', repeatCount); await p.setInt('goal', dailyGoal); await p.setDouble('fontSize', fontSize);
    await p.setStringList('memorized', memorized.map((e) => e.toString()).toList());
    await p.setStringList('fav', favorites.map((e) => e.toString()).toList());
    await p.setStringList('bookmarks', bookmarks.toList()); await p.setInt('quizScore', quizScore);
    await p.setString('userName', userName); await p.setBool('askedName', _askedName);
  }
  Future<void> _askName({bool firstTime = false}) async {
    String temp = userName;
    String? result = await showDialog<String>(
      context: navigatorKey.currentContext!,
      barrierDismissible: !firstTime,
      builder: (c) {
        return AlertDialog(
          title: Text(firstTime ? 'أهلاً بك في حفظي 🕌' : 'تغيير الاسم'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(firstTime ? 'وش اسمك؟ عشان نناديك فيه' : 'اكتب اسمك الجديد'),
            const SizedBox(height: 12),
            TextField(
              autofocus: true,
              decoration: const InputDecoration(hintText: 'مثال: البراء', border: OutlineInputBorder()),
              onChanged: (v) => temp = v.trim(),
            ),
          ]),
          actions: [
            if (!firstTime) TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
            ElevatedButton(onPressed: () => Navigator.pop(c, temp), child: Text(firstTime ? 'ابدأ الحفظ' : 'حفظ')),
            if (firstTime) TextButton(onPressed: () => Navigator.pop(c, ''), child: const Text('تخطي')),
          ],
        );
      },
    );
    if (result != null) {
      setState(() { userName = result; _askedName = true; });
      await _save();
    } else if (firstTime) {
      setState(() => _askedName = true);
      await _save();
    }
  }
  void _openSurah(Map<String, dynamic> s) {
    navigatorKey.currentState!.push(MaterialPageRoute(builder: (_) => SurahDetailPage(surah: s, reciterCode: reciterCode, reciterName: reciterName, repeatCount: repeatCount, fontSize: fontSize, themeColor: themeColor, isDark: isDark, isMemorized: memorized.contains(s['number']), bookmarks: bookmarks, onMemorized: () { setState(() { memorized.contains(s['number']) ? memorized.remove(s['number']) : memorized.add(s['number']); }); _save(); }, onBookmark: (k) { setState(() { bookmarks.contains(k) ? bookmarks.remove(k) : bookmarks.add(k); }); _save(); }, onFontSize: (v) { setState(() => fontSize = v); _save(); })));
  }
  @override Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey, debugShowCheckedModeBanner: false, title: 'حفظي',
      theme: ThemeData(useMaterial3: true, brightness: isDark ? Brightness.dark : Brightness.light, colorSchemeSeed: themeColor),
      home: Scaffold(
        body: IndexedStack(index: currentIndex, children: [
          HomePage(userName: userName, themeColor: themeColor, streakDays: streakDays, totalAyahs: totalAyahsMemorized, memorized: memorized, bookmarks: bookmarks, onGoMushaf: () => setState(() => currentIndex = 1), onGoTests: () => setState(() => currentIndex = 3), onOpen: _openSurah),
          MushafPage(favorites: favorites, memorized: memorized, onFav: (n) { setState(() { favorites.contains(n) ? favorites.remove(n) : favorites.add(n); }); _save(); }, onOpen: _openSurah),
          HifzPage(memorized: memorized, bookmarks: bookmarks, onOpen: _openSurah),
          TestsPage(quizScore: quizScore, onScore: (v) { setState(() => quizScore += v); _save(); }, onOpen: _openSurah),
          SettingsPage(userName: userName, onChangeName: () => _askName(firstTime: false), isDark: isDark, onDark: (v) { setState(() => isDark = v); _save(); }, themeColor: themeColor, onThemeColor: (c) { setState(() => themeColor = c); _save(); }, reciterCode: reciterCode, repeatCount: repeatCount, dailyGoal: dailyGoal, fontSize: fontSize, onReciter: (code, name) { setState(() { reciterCode = code; reciterName = name; }); _save(); }, onRepeat: (v) { setState(() => repeatCount = v); _save(); }, onGoal: (v) { setState(() => dailyGoal = v); _save(); }, onFontSize: (v) { setState(() => fontSize = v); _save(); }),
        ]),
        bottomNavigationBar: NavigationBar(selectedIndex: currentIndex, onDestinationSelected: (i) => setState(() => currentIndex = i), destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.book), label: 'الحفظ'),
          NavigationDestination(icon: Icon(Icons.favorite), label: 'المراجعة'),
          NavigationDestination(icon: Icon(Icons.quiz), label: 'الاختبارات'),
          NavigationDestination(icon: Icon(Icons.person), label: 'حسابي'),
        ]),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final String userName; final Color themeColor; final int streakDays; final int totalAyahs; final Set<int> memorized; final Set<String> bookmarks; final VoidCallback onGoMushaf; final VoidCallback onGoTests; final Function(Map<String, dynamic>) onOpen;
  const HomePage({super.key, required this.userName, required this.themeColor, required this.streakDays, required this.totalAyahs, required this.memorized, required this.bookmarks, required this.onGoMushaf, required this.onGoTests, required this.onOpen});
  @override Widget build(BuildContext context) {
    String displayName = userName.isEmpty ? 'حافظ القرآن' : userName;
    String firstLetter = displayName.isNotEmpty ? displayName[0] : 'ح';
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        CircleAvatar(radius: 26, backgroundColor: Colors.brown, child: Text(firstLetter, style: const TextStyle(color: Colors.white, fontSize: 22))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('السلام عليكم،', style: TextStyle(color: Colors.grey)), Text('$displayName 👋', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))])),
        IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none, color: Colors.green)),
      ]),
      const Text('واصل الحفظ، فأنت قريب من إتمام الجزء ٣٠', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _statCard('مجموع الآيات', '247', '15 آية هذا الأسبوع', Icons.emoji_events, Colors.amber)),
        const SizedBox(width: 8),
        Expanded(child: _statCard('سلسلة الحفظ', '12 يوماً', 'متتالي', Icons.local_fire_department, Colors.orange)),
      ]),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'].map((d) => Column(children: [Text(d, style: const TextStyle(fontSize: 11)), const SizedBox(height: 4), CircleAvatar(radius: 12, backgroundColor: themeColor, child: const Icon(Icons.check, size: 14, color: Colors.white))])).toList()),
      const SizedBox(height: 12),
      Container(decoration: BoxDecoration(color: themeColor, borderRadius: BorderRadius.circular(20)), padding: const EdgeInsets.all(16), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)), child: const Text('هدف اليوم', style: TextStyle(color: Colors.white))),
          const SizedBox(height: 8), const Text('حفظ 5 آيات', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const Text('من سورة الكهف • الآيات 1 - 5', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 10), const LinearProgressIndicator(value: 0.6, backgroundColor: Colors.white24, color: Colors.white),
          const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('3 من 5 آيات', style: TextStyle(color: Colors.white)), Text('متبقي 2 آيات', style: TextStyle(color: Colors.white))]),
          const SizedBox(height: 10),
          Row(children: [Expanded(child: ElevatedButton(onPressed: onGoMushaf, style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black), child: const Text('متابعة الحفظ ←'))), const SizedBox(width: 8), OutlinedButton.icon(onPressed: onGoTests, style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white)), icon: const Icon(Icons.play_arrow, size: 16), label: const Text('مراجعة'))]),
        ])),
        const SizedBox(width: 10),
        Stack(alignment: Alignment.center, children: [const SizedBox(width: 90, height: 90, child: CircularProgressIndicator(value: 0.6, strokeWidth: 8, backgroundColor: Colors.white24, color: Colors.white)), const Column(children: [Text('60%', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), Text('أنجزت اليوم', style: TextStyle(color: Colors.white70, fontSize: 11))])]),
      ])),
      const SizedBox(height: 16),
      _sectionTitle('متابعة الحفظ'),
      Card(child: ListTile(leading: Container(width: 52, height: 52, decoration: BoxDecoration(color: themeColor, borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('الكهف', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))), title: const Text('سورة الكهف', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('الآيات 1 - 5 • 5 آيات\nتم حفظ 3 آيات'), trailing: Column(children: [Stack(alignment: Alignment.center, children: [SizedBox(width: 44, height: 44, child: CircularProgressIndicator(value: 0.6, color: themeColor)), const Text('60%', style: TextStyle(fontSize: 11))]), const Text('أنجزت اليوم', style: TextStyle(fontSize: 10))]), onTap: () => onOpen(surahs[17]))),
      const SizedBox(height: 12),
      _sectionTitle('التوصية اليومية'),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [const Text('﴿ وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا ﴾', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const Text('سورة المزمل • الآية 4', style: TextStyle(color: Colors.grey)), ElevatedButton(onPressed: onGoTests, child: const Text('ابدأ المراجعة'))]))),
      const SizedBox(height: 12),
      _sectionTitle('إشاراتي المرجعية'),
      Row(children: [
        Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Text('سورة البقرة', style: TextStyle(fontWeight: FontWeight.bold)), const Spacer(), Icon(Icons.bookmark, color: themeColor)]), const Text('آية 255 • آية الكرسي'), const Text('قبل يومين •', style: TextStyle(color: Colors.green))])))),
        const SizedBox(width: 8),
        Expanded(child: Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [const Text('سورة الملك', style: TextStyle(fontWeight: FontWeight.bold)), const Spacer(), Icon(Icons.bookmark, color: themeColor)]), const Text('الآية 15'), const Text('قبل 3 أيام •', style: TextStyle(color: Colors.grey))])))),
      ]),
    ]));
  }
  Widget _statCard(String t, String v, String s, IconData ic, Color c) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Text(v, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const Spacer(), Icon(ic, color: c)]), Text(t, style: const TextStyle(fontWeight: FontWeight.bold)), Text(s, style: const TextStyle(color: Colors.grey, fontSize: 12))])));
  Widget _sectionTitle(String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const Spacer(), const Text('عرض الكل <', style: TextStyle(color: Colors.grey))]));
}

class MushafPage extends StatefulWidget { final Set<int> favorites; final Set<int> memorized; final Function(int) onFav; final Function(Map<String, dynamic>) onOpen; const MushafPage({super.key, required this.favorites, required this.memorized, required this.onFav, required this.onOpen}); @override State<MushafPage> createState() => _MushafPageState(); }
class _MushafPageState extends State<MushafPage> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    var list = surahs.where((s) => q.isEmpty || (s['name'] as String).contains(q)).toList();
    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Text('المصحف', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Spacer(),
                Chip(label: Text('بدون نت ✓'), backgroundColor: Colors.greenAccent),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'ابحث عن سورة...',
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
              onChanged: (v) => setState(() => q = v),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (c, i) {
                var s = list[i];
                bool fav = widget.favorites.contains(s['number']);
                bool mem = widget.memorized.contains(s['number']);
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${s['number']}')),
                    title: Text(s['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${s['english']} • ${s['ayahs']} آيات • ${s['type']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (mem) const Icon(Icons.check_circle, color: Colors.green),
                        IconButton(
                          icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? Colors.red : null),
                          onPressed: () => widget.onFav(s['number']),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 14),
                      ],
                    ),
                    onTap: () => widget.onOpen(s),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
class HifzPage extends StatelessWidget { final Set<int> memorized; final Set<String> bookmarks; final Function(Map<String, dynamic>) onOpen; const HifzPage({super.key, required this.memorized, required this.bookmarks, required this.onOpen}); @override Widget build(BuildContext context) { var list = surahs.where((s) => memorized.contains(s['number'])).toList(); return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [const Text('سور حفظتها', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), if (list.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('لم تحفظ أي سورة بعد'))), ...list.map((s) => Card(child: ListTile(leading: const Icon(Icons.check_circle, color: Colors.green), title: Text(s['name']), onTap: () => onOpen(s)))), const SizedBox(height: 16), const Text('إشاراتي المرجعية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), ...bookmarks.map((b) => Card(child: ListTile(leading: const Icon(Icons.bookmark, color: Colors.amber), title: Text('سورة $b')))) ])); } }

class TestsPage extends StatefulWidget { final int quizScore; final Function(int) onScore; final Function(Map<String, dynamic>) onOpen; const TestsPage({super.key, required this.quizScore, required this.onScore, required this.onOpen}); @override State<TestsPage> createState() => _TestsPageState(); }
class _TestsPageState extends State<TestsPage> {
  String? currentAyah; String? currentSurahName; bool revealed = false; String result = '';
  Future<void> _newQuiz() async { var pool = surahs.where((s) => (s['ayahs'] as int) <= 20).toList(); var s = pool[Random().nextInt(pool.length)]; var ayahs = await fetchSurahAyahs(s['number'], 'quran-uthmani'); if (ayahs.isEmpty) return; var a = ayahs[Random().nextInt(ayahs.length)]; setState(() { currentAyah = a['text']; currentSurahName = s['name']; revealed = false; result = ''; }); }
  @override Widget build(BuildContext context) { return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
    Container(decoration: BoxDecoration(color: const Color(0xFF1B7A4B), borderRadius: BorderRadius.circular(16)), padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('نقاطك الحالية', style: TextStyle(color: Colors.white70)), Text('${widget.quizScore} نقطة', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)), const Row(children: [Chip(label: Text('المستوى 4')), SizedBox(width: 8), Chip(label: Text('86% أفضل نتيجة')), SizedBox(width: 8), Chip(label: Text('12 يوم متتالي'))])])),
    const SizedBox(height: 12), const Text('أنواع الاختبارات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    Card(color: Colors.green.shade50, child: ListTile(leading: const Icon(Icons.mic, color: Colors.green, size: 32), title: const Text('اختبار الحفظ المخصص - بصوتك', style: TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('اختر السورة ومن آية إلى آية وسمّع بصوتك'), trailing: const Icon(Icons.arrow_forward_ios), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomVoiceTestPage())))),
    const Card(child: ListTile(leading: Icon(Icons.book, color: Colors.green), title: Text('اختبار الحفظ'), subtitle: Text('أكمل الآية الناقصة من ذاكرتك • 10 أسئلة • 5 دقائق'), trailing: Icon(Icons.arrow_forward_ios))),
    const Card(child: ListTile(leading: Icon(Icons.refresh, color: Colors.blue), title: Text('اختبار المراجعة'), subtitle: Text('تثبيت ما حفظته سابقاً • 15 سؤال • 7 دقائق'), trailing: Icon(Icons.arrow_forward_ios))),
    const Card(child: ListTile(leading: Icon(Icons.headphones, color: Colors.orange), title: Text('اختبار الاستماع'), subtitle: Text('استمع واختر الآية الصحيحة • 10 أسئلة • 6 دقائق'), trailing: Icon(Icons.arrow_forward_ios))),
    const SizedBox(height: 12),
    Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('اختبار سريع - أكمل الآية', style: TextStyle(fontWeight: FontWeight.bold)), if (currentAyah == null) const Text('اضغط سؤال جديد'), if (currentAyah != null) ...[Text('من سورة: $currentSurahName'), Text(revealed ? currentAyah! : '${currentAyah!.split(' ').take(2).join(' ')} ...', style: const TextStyle(fontSize: 22)), if (!revealed) ElevatedButton(onPressed: () => setState(() => revealed = true), child: const Text('أظهر الآية')), if (revealed) Row(children: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () { widget.onScore(10); setState(() => result = 'أحسنت! +10'); }, child: const Text('صح ✓', style: TextStyle(color: Colors.white))), const SizedBox(width: 8), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => setState(() => result = 'راجعها'), child: const Text('خطأ ✗', style: TextStyle(color: Colors.white)))]), if (result.isNotEmpty) Text(result)], ElevatedButton.icon(onPressed: _newQuiz, icon: const Icon(Icons.refresh), label: const Text('سؤال جديد'))]))),
    const SizedBox(height: 12), const Text('آخر النتائج', style: TextStyle(fontWeight: FontWeight.bold)),
    const Card(child: ListTile(title: Text('اختبار الحفظ - 90%'), subtitle: Text('9 / 10 - سورة الكهف'))),
    const Card(child: ListTile(title: Text('اختبار المراجعة - 80%'), subtitle: Text('9 / 10 - جزء عم'))),
    const Card(child: ListTile(title: Text('اختبار الاستماع - 100%'), subtitle: Text('10 / 10 - سورة يوسف'))),
  ])); }
}

class CustomVoiceTestPage extends StatefulWidget { const CustomVoiceTestPage({super.key}); @override State<CustomVoiceTestPage> createState() => _CustomVoiceTestPageState(); }
class _CustomVoiceTestPageState extends State<CustomVoiceTestPage> {
  int surahNum = 2; int fromAyah = 1; int toAyah = 5; String hideMode = 'كامل'; bool started = false; bool revealed = false; List testAyahs = []; bool isRecording = false; String selfResult = '';
  Future<void> _start() async { try { var all = await fetchSurahAyahs(surahNum, 'quran-uthmani'); if (all.isEmpty) throw Exception('فارغ'); var f = all.where((a) => a['numberInSurah'] >= fromAyah && a['numberInSurah'] <= toAyah).toList(); setState(() { testAyahs = f; started = true; revealed = false; selfResult = ''; }); } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر تحميل الآيات'))); } }
  String _disp(String t) { if (hideMode == 'بدون') return t; if (hideMode == 'كامل') return '••••••••••••'; var w = t.split(' '); return '${w.take(2).join(' ')} ••••'; }
  @override Widget build(BuildContext context) { var surah = surahs.firstWhere((s) => s['number'] == surahNum); int maxA = surah['ayahs']; return Scaffold(appBar: AppBar(title: const Text('اختبار الحفظ المخصص')), body: ListView(padding: const EdgeInsets.all(16), children: [const Text('إعداد الاختبار', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), const SizedBox(height: 10), DropdownButtonFormField<int>(value: surahNum, decoration: const InputDecoration(labelText: 'اختر السورة', border: OutlineInputBorder()), items: surahs.map((s) => DropdownMenuItem<int>(value: s['number'] as int, child: Text('${s['name']} - ${s['ayahs']} آية'))).toList(), onChanged: (v) => setState(() { surahNum = v!; fromAyah = 1; toAyah = 5; started = false; })), const SizedBox(height: 12), Row(children: [Expanded(child: DropdownButtonFormField<int>(value: fromAyah, decoration: const InputDecoration(labelText: 'من آية', border: OutlineInputBorder()), items: List.generate(maxA, (i) => i + 1).map((n) => DropdownMenuItem(value: n, child: Text('آية $n'))).toList(), onChanged: (v) => setState(() => fromAyah = v!))), const SizedBox(width: 10), Expanded(child: DropdownButtonFormField<int>(value: toAyah.clamp(1, maxA), decoration: const InputDecoration(labelText: 'إلى آية', border: OutlineInputBorder()), items: List.generate(maxA, (i) => i + 1).map((n) => DropdownMenuItem(value: n, child: Text('آية $n'))).toList(), onChanged: (v) => setState(() => toAyah = v!)))]), Padding(padding: const EdgeInsets.only(top: 8), child: Text('سيتم اختبارك من الآيات $fromAyah إلى $toAyah من سورة ${surah['name']}', style: const TextStyle(color: Colors.grey))), const SizedBox(height: 12), const Text('وضع إخفاء النص', style: TextStyle(fontWeight: FontWeight.bold)), Wrap(spacing: 8, children: ['كامل', 'تدريجي', 'بدون'].map((m) => ChoiceChip(label: Text(m), selected: hideMode == m, onSelected: (_) => setState(() => hideMode = m))).toList()), const SizedBox(height: 16), ElevatedButton.icon(onPressed: _start, icon: const Icon(Icons.play_arrow), label: const Text('ابدأ الاختبار')), if (started) ...[const SizedBox(height: 20), const Text('سمّع بصوتك الآن', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), ...testAyahs.map((a) => Card(child: ListTile(title: Text(revealed ? a['text'] : _disp(a['text']), textAlign: TextAlign.right, style: const TextStyle(fontSize: 20)), subtitle: Text('آية ${a['numberInSurah']}')))), Center(child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: isRecording ? Colors.red : Colors.green), onPressed: () => setState(() => isRecording = !isRecording), icon: Icon(isRecording ? Icons.stop : Icons.mic), label: Text(isRecording ? 'إيقاف التسجيل' : 'اضغط للتسجيل - اقرأ بصوتك'))), if (!revealed) ElevatedButton(onPressed: () => setState(() => revealed = true), child: const Text('عرض الآيات للمراجعة')), if (revealed) Row(children: [Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: () => setState(() => selfResult = 'أتقنتها ✓'), child: const Text('أتقنتها ✓', style: TextStyle(color: Colors.white)))), const SizedBox(width: 8), Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), onPressed: () => setState(() => selfResult = 'أخطاء بسيطة'), child: const Text('أخطاء بسيطة', style: TextStyle(color: Colors.white)))), const SizedBox(width: 8), Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => setState(() => selfResult = 'أحتاج إعادة'), child: const Text('أحتاج إعادة', style: TextStyle(color: Colors.white))))]), if (selfResult.isNotEmpty) Text('نتيجتك: $selfResult', textAlign: TextAlign.center)]])); }
}

class SettingsPage extends StatelessWidget {
  final String userName; final VoidCallback onChangeName; final bool isDark; final Function(bool) onDark; final Color themeColor; final Function(Color) onThemeColor; final String reciterCode; final int repeatCount; final int dailyGoal; final double fontSize; final Function(String, String) onReciter; final Function(int) onRepeat; final Function(int) onGoal; final Function(double) onFontSize;
  const SettingsPage({super.key, required this.userName, required this.onChangeName, required this.isDark, required this.onDark, required this.themeColor, required this.onThemeColor, required this.reciterCode, required this.repeatCount, required this.dailyGoal, required this.fontSize, required this.onReciter, required this.onRepeat, required this.onGoal, required this.onFontSize});
  @override Widget build(BuildContext context) { return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [const Center(child: Text('الإعدادات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))), const Center(child: Text('تخصيص تجربتك مع القرآن', style: TextStyle(color: Colors.grey))), const SizedBox(height: 16),
  Card(child: ListTile(leading: CircleAvatar(child: Text(userName.isEmpty ? 'ح' : userName[0])), title: Text(userName.isEmpty ? 'حافظ القرآن' : userName, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: const Text('اضغط لتغيير اسمك'), trailing: const Icon(Icons.edit), onTap: onChangeName)),
  const SizedBox(height: 16), const Text('استوديو الألوان', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const Text('اختر لون الواجهة الرئيسي', style: TextStyle(color: Colors.grey)), const SizedBox(height: 8), Wrap(spacing: 12, children: themeColors.map((c) { Color col = c['color'] as Color; bool sel = themeColor.value == col.value; return GestureDetector(onTap: () => onThemeColor(col), child: Column(children: [CircleAvatar(backgroundColor: col, radius: 26, child: sel ? const Icon(Icons.check, color: Colors.white) : null), Text(c['name'] as String)])); }).toList()), const SizedBox(height: 16), Row(children: [const Text('حجم الخط', style: TextStyle(fontWeight: FontWeight.bold)), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)), child: Text('${fontSize.toInt()}', style: const TextStyle(color: Colors.green)))]), const Text('حجم المصحف خط القراءة', style: TextStyle(color: Colors.grey)), Slider(min: 16, max: 32, value: fontSize, onChanged: onFontSize), Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)), child: const Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textAlign: TextAlign.center, style: TextStyle(fontSize: 20))), const SizedBox(height: 16), const Text('المظهر', style: TextStyle(fontWeight: FontWeight.bold)), SwitchListTile(title: const Text('الوضع الليلي'), subtitle: const Text('تفعيل المظهر الداكن لتقليل إجهاد العين'), value: isDark, onChanged: onDark), const ListTile(title: Text('الوضع النهاري'), subtitle: Text('المظهر الفاتح الافتراضي'), leading: Icon(Icons.wb_sunny, color: Colors.amber)), const Divider(), const Text('اختيار القارئ', style: TextStyle(fontWeight: FontWeight.bold)), const Text('الصوت المفضل لتلاوة القرآن', style: TextStyle(color: Colors.grey)), ...reciters.map((r) => RadioListTile<String>(title: Text(r['name']!), subtitle: const Text('مرتل - الحرم المكي'), value: r['code']!, groupValue: reciterCode, onChanged: (v) => onReciter(v!, r['name']!))), const Divider(), const Text('عدد التكرار', style: TextStyle(fontWeight: FontWeight.bold)), Wrap(spacing: 8, children: [1, 3, 5, 10].map((n) => ChoiceChip(label: Text('$n'), selected: repeatCount == n, onSelected: (_) => onRepeat(n))).toList()), const SizedBox(height: 12), const Text('هدف اليوم', style: TextStyle(fontWeight: FontWeight.bold)), Wrap(spacing: 8, children: [3, 5, 10, 20].map((n) => ChoiceChip(label: Text('$n'), selected: dailyGoal == n, onSelected: (_) => onGoal(n))).toList()), const SizedBox(height: 16), SwitchListTile(title: const Text('التنبيهات'), subtitle: const Text('أذكار الصباح والمساء والتذكيرات'), value: false, onChanged: (_) {}), const Card(child: ListTile(leading: Icon(Icons.wifi_off, color: Colors.green), title: Text('وضع بدون نت'), subtitle: Text('النص يعمل بدون إنترنت'))), ])); }
}

class SurahDetailPage extends StatefulWidget {
  final Map<String, dynamic> surah; final String reciterCode; final String reciterName; final int repeatCount; final double fontSize; final Color themeColor; final bool isDark; final bool isMemorized; final Set<String> bookmarks; final VoidCallback onMemorized; final Function(String) onBookmark; final Function(double) onFontSize;
  const SurahDetailPage({super.key, required this.surah, required this.reciterCode, required this.reciterName, required this.repeatCount, required this.fontSize, required this.themeColor, required this.isDark, required this.isMemorized, required this.bookmarks, required this.onMemorized, required this.onBookmark, required this.onFontSize});
  @override State<SurahDetailPage> createState() => _SurahDetailPageState();
}
class _SurahDetailPageState extends State<SurahDetailPage> {
  late Future<List> _future; final AudioPlayer _player = AudioPlayer();
  bool isPlaying = false; bool hideText = false; bool showTafsir = true; bool showTrans = false; late int repeat; late double fontSize;
  @override void initState() { super.initState(); repeat = widget.repeatCount; fontSize = widget.fontSize; _future = fetchSurahAyahs(widget.surah['number'], widget.reciterCode); }
  @override void dispose() { _player.dispose(); super.dispose(); }
  Future<void> _play() async { try { await _player.stop(); await _player.play(UrlSource('https://cdn.islamic.network/quran/audio-surah/128/${widget.reciterCode}/${widget.surah['number']}.mp3')); setState(() => isPlaying = true); } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الصوت يحتاج إنترنت'))); } }
  @override Widget build(BuildContext context) {
    bool dark = widget.isDark;
    return Scaffold(backgroundColor: dark ? Colors.black : const Color(0xFFFBF8F0), appBar: AppBar(backgroundColor: dark ? Colors.black : const Color(0xFFFBF8F0), title: Text('سورة ${widget.surah['name']}'), actions: [IconButton(icon: const Icon(Icons.share), onPressed: () => Share.share('سورة ${widget.surah['name']}')), IconButton(icon: const Icon(Icons.bookmark_border), onPressed: widget.onMemorized)]),
      body: FutureBuilder<List>(future: _future, builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError || !snap.hasData) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('تعذر التحميل'), ElevatedButton(onPressed: () => setState(() => _future = fetchSurahAyahs(widget.surah['number'], widget.reciterCode)), child: const Text('حاول مرة ثانية'))]));
        List ayahs = snap.data!;
        String fullText = ayahs.map((a) => "${a['text']} ﴿${a['numberInSurah']}﴾").join(' ');
        return Column(children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [const CircleAvatar(child: Icon(Icons.person)), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.reciterName, style: const TextStyle(fontWeight: FontWeight.bold)), const Text('التلاوة • رواية حفص عن عاصم', style: TextStyle(color: Colors.grey, fontSize: 12))])), IconButton(icon: const Icon(Icons.settings), onPressed: () => Navigator.pop(context))])),
          Padding(padding: const EdgeInsets.all(12), child: Row(children: [FilterChip(label: const Text('التفسير'), selected: showTafsir, onSelected: (v) => setState(() => showTafsir = v)), const SizedBox(width: 6), FilterChip(label: const Text('الترجمة'), selected: showTrans, onSelected: (v) => setState(() => showTrans = v)), const SizedBox(width: 6), FilterChip(label: const Text('الخط'), selected: false, onSelected: (_) { setState(() => fontSize += 2); widget.onFontSize(fontSize); }), const Spacer(), IconButton(icon: Icon(hideText ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => hideText = !hideText))])),
          Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children: [
            Text(hideText ? '••••••••••••' : fullText, textAlign: TextAlign.center, style: TextStyle(fontSize: fontSize, height: 2.1, color: dark ? Colors.white : Colors.black)),
            const SizedBox(height: 16),
            if (showTafsir) Container(decoration: BoxDecoration(color: dark ? Colors.grey.shade900 : Colors.green.shade50, borderRadius: BorderRadius.circular(12), border: Border(right: BorderSide(color: widget.themeColor, width: 4))), padding: const EdgeInsets.all(14), child: FutureBuilder<String>(future: fetchTafsir(widget.surah['number'], 1), builder: (c, s) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(Icons.book, color: widget.themeColor), const SizedBox(width: 6), const Text('التفسير', style: TextStyle(fontWeight: FontWeight.bold))]), const SizedBox(height: 6), Text(s.data ?? '...')]))),
          ]))),
          Container(decoration: BoxDecoration(color: dark ? Colors.grey.shade900 : Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))), padding: const EdgeInsets.all(12), child: Column(children: [
            Row(children: [ClipRRect(borderRadius: BorderRadius.circular(8), child: Container(width: 44, height: 44, color: widget.themeColor, child: const Icon(Icons.menu_book, color: Colors.white))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('سورة ${widget.surah['name']}', style: const TextStyle(fontWeight: FontWeight.bold)), Text(widget.reciterName, style: const TextStyle(color: Colors.grey, fontSize: 12))])), IconButton(icon: const Icon(Icons.keyboard_arrow_down), onPressed: () {})]),
            Slider(value: 0.2, onChanged: (_) {}),
            const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('01:27'), Text('01:27 / 01:27')]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              const Column(children: [Chip(label: Text('1.0x')), Text('السرعة', style: TextStyle(fontSize: 10))]),
              IconButton(icon: const Icon(Icons.repeat), onPressed: () {}),
              IconButton(icon: const Icon(Icons.skip_previous, size: 32), onPressed: () {}),
              CircleAvatar(radius: 26, backgroundColor: widget.themeColor, child: IconButton(icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white), onPressed: () async { if (isPlaying) { await _player.pause(); setState(() => isPlaying = false); } else { _play(); } })),
              IconButton(icon: const Icon(Icons.skip_next, size: 32), onPressed: () {}),
              Column(children: [IconButton(icon: const Icon(Icons.repeat_one), onPressed: () {}), Text('كرر: $repeat', style: const TextStyle(fontSize: 10))]),
            ]),
            const Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [TextButton(onPressed: null, child: Text('تكرار الآية')), TextButton(onPressed: null, child: Text('تكرار السورة')), TextButton(onPressed: null, child: Text('مؤقت اليوم')), TextButton(onPressed: null, child: Text('قائمة التشغيل'))]),
          ])),
        ]);
      }),
    );
  }
}
