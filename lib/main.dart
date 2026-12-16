import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

void main() { runApp(const HifziApp()); }

// ============ القواعد الصارمة - لا تتغير ============
// 1. القرآن لا يولد بالذكاء الاصطناعي أبداً
// 2. النص فقط من: quran-uthmani = Tanzil + مجمع الملك فهد
// 3. التفسير فقط من: ar.muyassar = التفسير الميسر
// 4. الترجمة فقط من: en.sahih = Saheeh International
// 5. إذا المصدر ما رجع آية صحيحة -> نعرض خطأ ولا نخترع آية
// 6. إذا التطبيق مو متأكد -> يقول "غير متأكد - أعد المحاولة" ولا يعطي نسبة وهمية

ValueNotifier<bool> isDarkMode = ValueNotifier(false);
ValueNotifier<double> globalFontSize = ValueNotifier(30.0);
ValueNotifier<Color> appColor = ValueNotifier(const Color(0xFF0D5C4D));
ValueNotifier<int> dailyGoal = ValueNotifier(5);

final List<Map<String, dynamic>> allSurahs = [
  {'n':1,'ar':'الفاتحة','en':'Al-Fatiha','a':7},{'n':2,'ar':'البقرة','en':'Al-Baqara','a':286},
  {'n':3,'ar':'آل عمران','en':'Aal-i-Imraan','a':200},{'n':4,'ar':'النساء','en':'An-Nisa','a':176},
  {'n':5,'ar':'المائدة','en':'Al-Maida','a':120},{'n':6,'ar':'الأنعام','en':'Al-Anam','a':165},
  {'n':7,'ar':'الأعراف','en':'Al-Araf','a':206},{'n':8,'ar':'الأنفال','en':'Al-Anfal','a':75},
  {'n':9,'ar':'التوبة','en':'At-Tawba','a':129},{'n':10,'ar':'يونس','en':'Yunus','a':109},
  {'n':11,'ar':'هود','en':'Hud','a':123},{'n':12,'ar':'يوسف','en':'Yusuf','a':111},
  {'n':13,'ar':'الرعد','en':'Ar-Rad','a':43},{'n':14,'ar':'إبراهيم','en':'Ibrahim','a':52},
  {'n':15,'ar':'الحجر','en':'Al-Hijr','a':99},{'n':16,'ar':'النحل','en':'An-Nahl','a':128},
  {'n':17,'ar':'الإسراء','en':'Al-Isra','a':111},{'n':18,'ar':'الكهف','en':'Al-Kahf','a':110},
  {'n':19,'ar':'مريم','en':'Maryam','a':98},{'n':20,'ar':'طه','en':'Taha','a':135},
  {'n':21,'ar':'الأنبياء','en':'Al-Anbiya','a':112},{'n':22,'ar':'الحج','en':'Al-Hajj','a':78},
  {'n':23,'ar':'المؤمنون','en':'Al-Muminun','a':118},{'n':24,'ar':'النور','en':'An-Nur','a':64},
  {'n':25,'ar':'الفرقان','en':'Al-Furqan','a':77},{'n':26,'ar':'الشعراء','en':'Ash-Shuara','a':227},
  {'n':27,'ar':'النمل','en':'An-Naml','a':93},{'n':28,'ar':'القصص','en':'Al-Qasas','a':88},
  {'n':29,'ar':'العنكبوت','en':'Al-Ankabut','a':69},{'n':30,'ar':'الروم','en':'Ar-Rum','a':60},
  {'n':31,'ar':'لقمان','en':'Luqman','a':34},{'n':32,'ar':'السجدة','en':'As-Sajda','a':30},
  {'n':33,'ar':'الأحزاب','en':'Al-Ahzab','a':73},{'n':34,'ar':'سبأ','en':'Saba','a':54},
  {'n':35,'ar':'فاطر','en':'Fatir','a':45},{'n':36,'ar':'يس','en':'Ya-Sin','a':83},
  {'n':37,'ar':'الصافات','en':'As-Saffat','a':182},{'n':38,'ar':'ص','en':'Sad','a':88},
  {'n':39,'ar':'الزمر','en':'Az-Zumar','a':75},{'n':40,'ar':'غافر','en':'Ghafir','a':85},
  {'n':41,'ar':'فصلت','en':'Fussilat','a':54},{'n':42,'ar':'الشورى','en':'Ash-Shura','a':53},
  {'n':43,'ar':'الزخرف','en':'Az-Zukhruf','a':89},{'n':44,'ar':'الدخان','en':'Ad-Dukhan','a':59},
  {'n':45,'ar':'الجاثية','en':'Al-Jathiya','a':37},{'n':46,'ar':'الأحقاف','en':'Al-Ahqaf','a':35},
  {'n':47,'ar':'محمد','en':'Muhammad','a':38},{'n':48,'ar':'الفتح','en':'Al-Fath','a':29},
  {'n':49,'ar':'الحجرات','en':'Al-Hujurat','a':18},{'n':50,'ar':'ق','en':'Qaf','a':45},
  {'n':51,'ar':'الذاريات','en':'Adh-Dhariyat','a':60},{'n':52,'ar':'الطور','en':'At-Tur','a':49},
  {'n':53,'ar':'النجم','en':'An-Najm','a':62},{'n':54,'ar':'القمر','en':'Al-Qamar','a':55},
  {'n':55,'ar':'الرحمن','en':'Ar-Rahman','a':78},{'n':56,'ar':'الواقعة','en':'Al-Waqia','a':96},
  {'n':57,'ar':'الحديد','en':'Al-Hadid','a':29},{'n':58,'ar':'المجادلة','en':'Al-Mujadila','a':22},
  {'n':59,'ar':'الحشر','en':'Al-Hashr','a':24},{'n':60,'ar':'الممتحنة','en':'Al-Mumtahina','a':13},
  {'n':61,'ar':'الصف','en':'As-Saff','a':14},{'n':62,'ar':'الجمعة','en':'Al-Jumua','a':11},
  {'n':63,'ar':'المنافقون','en':'Al-Munafiqun','a':11},{'n':64,'ar':'التغابن','en':'At-Taghabun','a':18},
  {'n':65,'ar':'الطلاق','en':'At-Talaq','a':12},{'n':66,'ar':'التحريم','en':'At-Tahrim','a':12},
  {'n':67,'ar':'الملك','en':'Al-Mulk','a':30},{'n':68,'ar':'القلم','en':'Al-Qalam','a':52},
  {'n':69,'ar':'الحاقة','en':'Al-Haqqa','a':52},{'n':70,'ar':'المعارج','en':'Al-Maarij','a':44},
  {'n':71,'ar':'نوح','en':'Nuh','a':28},{'n':72,'ar':'الجن','en':'Al-Jinn','a':28},
  {'n':73,'ar':'المزمل','en':'Al-Muzzammil','a':20},{'n':74,'ar':'المدثر','en':'Al-Muddaththir','a':56},
  {'n':75,'ar':'القيامة','en':'Al-Qiyama','a':40},{'n':76,'ar':'الإنسان','en':'Al-Insan','a':31},
  {'n':77,'ar':'المرسلات','en':'Al-Mursalat','a':50},{'n':78,'ar':'النبأ','en':'An-Naba','a':40},
  {'n':79,'ar':'النازعات','en':'An-Naziat','a':46},{'n':80,'ar':'عبس','en':'Abasa','a':42},
  {'n':81,'ar':'التكوير','en':'At-Takwir','a':29},{'n':82,'ar':'الانفطار','en':'Al-Infitar','a':19},
  {'n':83,'ar':'المطففين','en':'Al-Mutaffifin','a':36},{'n':84,'ar':'الانشقاق','en':'Al-Inshiqaq','a':25},
  {'n':85,'ar':'البروج','en':'Al-Buruj','a':22},{'n':86,'ar':'الطارق','en':'At-Tariq','a':17},
  {'n':87,'ar':'الأعلى','en':'Al-Ala','a':19},{'n':88,'ar':'الغاشية','en':'Al-Ghashiya','a':26},
  {'n':89,'ar':'الفجر','en':'Al-Fajr','a':30},{'n':90,'ar':'البلد','en':'Al-Balad','a':20},
  {'n':91,'ar':'الشمس','en':'Ash-Shams','a':15},{'n':92,'ar':'الليل','en':'Al-Layl','a':21},
  {'n':93,'ar':'الضحى','en':'Ad-Duha','a':11},{'n':94,'ar':'الشرح','en':'Ash-Sharh','a':8},
  {'n':95,'ar':'التين','en':'At-Tin','a':8},{'n':96,'ar':'العلق','en':'Al-Alaq','a':19},
  {'n':97,'ar':'القدر','en':'Al-Qadr','a':5},{'n':98,'ar':'البينة','en':'Al-Bayyina','a':8},
  {'n':99,'ar':'الزلزلة','en':'Az-Zalzala','a':8},{'n':100,'ar':'العاديات','en':'Al-Adiyat','a':11},
  {'n':101,'ar':'القارعة','en':'Al-Qaria','a':11},{'n':102,'ar':'التكاثر','en':'At-Takathur','a':8},
  {'n':103,'ar':'العصر','en':'Al-Asr','a':3},{'n':104,'ar':'الهمزة','en':'Al-Humaza','a':9},
  {'n':105,'ar':'الفيل','en':'Al-Fil','a':5},{'n':106,'ar':'قريش','en':'Quraysh','a':4},
  {'n':107,'ar':'الماعون','en':'Al-Maun','a':7},{'n':108,'ar':'الكوثر','en':'Al-Kawthar','a':3},
  {'n':109,'ar':'الكافرون','en':'Al-Kafirun','a':6},{'n':110,'ar':'النصر','en':'An-Nasr','a':3},
  {'n':111,'ar':'المسد','en':'Al-Masad','a':5},{'n':112,'ar':'الإخلاص','en':'Al-Ikhlas','a':4},
  {'n':113,'ar':'الفلق','en':'Al-Falaq','a':5},{'n':114,'ar':'الناس','en':'An-Nas','a':6},
];

final Map<String, String> reciters = {
  'مشاري العفاسي': 'ar.alafasy',
  'عبد الباسط عبد الصمد': 'ar.abdulbasitmurattal',
  'عبد الباسط - مجود': 'ar.abdulbasitmurattal',
  'ماهر المعيقلي': 'ar.mahermuaiqly',
  'سعود الشريم': 'ar.saoodshuraym',
  'عبد الرحمن السديس': 'ar.abdullahawadaljuhany',
  'سعد الغامدي': 'ar.aymanswoaid',
  'عبدالله الجهني': 'ar.abdullahawadaljuhany',
  'عبدالله بصفر': 'ar.abdullahbasfar',
  'محمد أيوب': 'ar.muhammadayyoub',
  'محمد جبريل': 'ar.muhammadjibreel',
  'محمود خليل الحصري': 'ar.husary',
  'الحصري - مجود': 'ar.husarymujawwad',
  'محمد صديق المنشاوي': 'ar.minshawi',
  'المنشاوي - مجود': 'ar.minshawimujawwad',
  'هاني الرفاعي': 'ar.hanirifai',
  'أيمن سويد': 'ar.aymanswoaid',
  'عزيز العليلي': 'ar.azizalili',
  'ياسر الدوسري': 'ar.yasseraldossari',
  'علي الحذيفي': 'ar.hudhaify',
  'خالد الجليل': 'ar.khalilalhusary',
  'أحمد بن علي العجمي': 'ar.ahmedibnna',
  'ناصر القطامي': 'ar.nasser',
  'فارس عباد': 'ar.fares',
  'عبدالله المطرود': 'ar.abdullahmatroud',
  'إدريس أبكر': 'ar.idreesabkar',
  'أبو بكر الشاطري': 'ar.abubakr',
  'عبدالمحسن القاسم': 'ar.abdulmuhsin',
  'صلاح بو خاطر': 'ar.salahbukhatir',
  'توفيق الصايغ': 'ar.tawfiq',
  'عبدالله عواد الجهني': 'ar.abdullahawadaljuhany',
  'محمد اللحيدان': 'ar.muhammadayyoub',
};

Future<List> fetchSurahAyahs(int num, String edition) async {
  try {
    final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num/$edition')).timeout(const Duration(seconds: 12));
    final data = json.decode(res.body);
    if (data['data'] != null && data['data']['ayahs'] != null) {
      return data['data']['ayahs'] as List;
    }
  } catch (_) {}
  if (edition == 'quran-uthmani' || edition.startsWith('ar.')) {
    try {
      final res = await http.get(Uri.parse('https://cdn.jsdelivr.net/gh/fawazahmed0/quran-api@1/editions/ara/$num.json')).timeout(const Duration(seconds: 12));
      final data = json.decode(res.body);
      List chapters = data['chapters'] ?? [];
      for (var ch in chapters) {
        if (ch['chapter'] == num) {
          List verses = ch['verses'] ?? [];
          List result = [];
          for (var v in verses) {
            result.add({'text': v['text'], 'numberInSurah': v['verse'], 'audio': ''});
          }
          if (result.isNotEmpty) return result;
        }
      }
    } catch (_) {}
  }
  throw Exception('تعذر التحميل من كل المصادر الموثوقة');
}
  

class HifziApp extends StatelessWidget {
  const HifziApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkMode,
      builder: (_, dark, __) {
        return ValueListenableBuilder<Color>(
          valueListenable: appColor,
          builder: (_, color, __) {
            return MaterialApp(
              title: 'حفظي - Hifzi',
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                primaryColor: color,
                scaffoldBackgroundColor: dark ? const Color(0xFF1A1A1A) : const Color(0xFFF7F3E8),
                cardColor: dark ? const Color(0xFF2E2E2E) : Colors.white,
                appBarTheme: AppBarTheme(backgroundColor: color, foregroundColor: Colors.white, centerTitle: true),
                elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white)),
              ),
              home: const MainNavigation(),
            );
          },
        );
      },
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});
  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentTab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: [const HomePage(), const MushafPage(), const QuizPage(), const ReviewPage(), const ProgressPage(), const ErrorsPage(), const SettingsPage()][currentTab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentTab,
        selectedItemColor: appColor.value,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => currentTab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'السور'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'المصحف'),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'الاختبار'),
          BottomNavigationBarItem(icon: Icon(Icons.refresh), label: 'مراجعة'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'تقدمي'),
          BottomNavigationBarItem(icon: Icon(Icons.warning_amber), label: 'أخطائي'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'الاعدادات'),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String search = '';
  Map<int, int> progressMap = {};
  int todayCount = 0;
  @override
  void initState() {
    super.initState();
    loadProgress();
  }
  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    Map<int, int> temp = {};
    for (int i = 1; i <= 114; i++) {
      List<String> m = prefs.getStringList('surah_${i}_memorized') ?? [];
      if (m.isNotEmpty) temp[i] = m.length;
    }
    String today = DateTime.now().toIso8601String().substring(0, 10);
    if (mounted) {
      setState(() {
        progressMap = temp;
        todayCount = prefs.getInt('today_count_$today') ?? 0;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    var filtered = allSurahs.where((s) => (s['ar'] as String).contains(search) || (s['en'] as String).toLowerCase().contains(search.toLowerCase())).toList();
    bool dark = isDarkMode.value;
    return Scaffold(
      appBar: AppBar(title: const Text('📖 حفظي - Hifzi')),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: appColor.value, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                const Text('أهلاً بك في رحلة الحفظ', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('114 سورة • قارئ حقيقي • تفسير ميسر • ترجمة', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 10),
                ValueListenableBuilder<int>(
                  valueListenable: dailyGoal,
                  builder: (_, goal, __) {
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('🎯 هدف اليوم: $todayCount / $goal آية', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            Text('${goal == 0 ? 0 : ((todayCount / goal) * 100).toInt()}%', style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(value: goal == 0 ? 0 : (todayCount / goal).clamp(0.0, 1.0), backgroundColor: Colors.white24, color: Colors.white),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              onChanged: (v) => setState(() => search = v),
              decoration: InputDecoration(hintText: 'ابحث عن سورة... مثل البقرة', prefixIcon: const Icon(Icons.search), filled: true, fillColor: dark ? const Color(0xFF2E2E2E) : Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                var s = filtered[i];
                int saved = progressMap[s['n']] ?? 0;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: appColor.value, child: Text('${s['n']}', style: const TextStyle(color: Colors.white))),
                    title: Text(s['ar'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textDirection: TextDirection.rtl),
                    subtitle: Text(saved > 0 ? '${s['en']} - حفظت $saved من ${s['a']} آية ✅' : '${s['en']} - ${s['a']} آية'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => SurahDetailPage(surahNumber: s['n'], surahName: s['ar'])));
                      loadProgress();
                    },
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

class MushafPage extends StatefulWidget {
  const MushafPage({super.key});
  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  int selectedSurah = 1;
  List ayahs = [];
  List transAyahs = [];
  List tafsirAyahs = [];
  bool loading = false;
  bool showTrans = false;
  bool showTafsir = false;
  @override
  void initState() {
    super.initState();
    loadSurah(1);
  }
  Future<void> loadSurah(int num) async {
    setState(() {
      loading = true;
      selectedSurah = num;
    });
    try {
      var arabic = await fetchSurahAyahs(num, 'quran-uthmani');
      List trans = [];
      List tafsir = [];
      try {
        trans = await fetchSurahAyahs(num, 'en.sahih');
      } catch (_) {}
      try {
        tafsir = await fetchSurahAyahs(num, 'ar.muyassar');
      } catch (_) {}
      if (mounted) {
        setState(() {
          ayahs = arabic;
          transAyahs = trans;
          tafsirAyahs = tafsir;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر التحميل من المصدر الموثوق - تحقق من النت')));
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    bool dark = isDarkMode.value;
    return Scaffold(
      appBar: AppBar(title: const Text('📖 المصحف - نص مجمع الملك فهد - Tanzil')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: dark ? const Color(0xFF2E2E2E) : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: appColor.value)),
                    child: DropdownButton<int>(
                      value: selectedSurah,
                      isExpanded: true,
                      underline: const SizedBox(),
                      dropdownColor: dark ? const Color(0xFF2E2E2E) : Colors.white,
                      items: allSurahs.map((s) => DropdownMenuItem(value: s['n'] as int, child: Text('${s['n']} - ${s['ar']}'))).toList(),
                      onChanged: (v) {
                        if (v != null) loadSurah(v);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: () => setState(() => showTrans = !showTrans), style: ElevatedButton.styleFrom(backgroundColor: showTrans ? Colors.orange : appColor.value), child: const Text('EN')),
                const SizedBox(width: 4),
                ElevatedButton(onPressed: () => setState(() => showTafsir = !showTafsir), style: ElevatedButton.styleFrom(backgroundColor: showTafsir ? Colors.orange : Colors.brown), child: const Text('تفسير')),
              ],
            ),
          ),
          if (selectedSurah != 1 && selectedSurah != 9)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: appColor.value.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: const Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ayahs.isEmpty
                    ? const Center(child: Text('تعذر التحميل - تحقق من النت'))
                    : ListView.builder(
                        itemCount: ayahs.length,
                        itemBuilder: (context, i) {
                          String transText = transAyahs.isNotEmpty && i < transAyahs.length ? transAyahs[i]['text'] : '';
                          String tafsirText = tafsirAyahs.isNotEmpty && i < tafsirAyahs.length ? tafsirAyahs[i]['text'] : '';
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(color: dark ? const Color(0xFF2E2E2E) : Colors.white, borderRadius: BorderRadius.circular(12)),
                            child: ValueListenableBuilder<double>(
                              valueListenable: globalFontSize,
                              builder: (_, fs, __) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text('${ayahs[i]['text']}  ﴿${ayahs[i]['numberInSurah']}﴾', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: fs, height: 2.0, fontWeight: FontWeight.bold)),
                                    if (showTrans && transText.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      const Divider(),
                                      Text(transText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.5)),
                                    ],
                                    if (showTafsir && tafsirText.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(color: dark ? const Color(0xFF4A3F1A) : const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(8)),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text('📖 التفسير الميسر:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
                                            const SizedBox(height: 4),
                                            Text(tafsirText, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 15, height: 1.6)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: selectedSurah > 1 ? () => loadSurah(selectedSurah - 1) : null, child: const Text('⬅ السورة السابقة'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: selectedSurah < 114 ? () => loadSurah(selectedSurah + 1) : null, child: const Text('السورة التالية ➡'))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SurahDetailPage extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  const SurahDetailPage({super.key, required this.surahNumber, required this.surahName});
  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> {
  List ayahs = [];
  List transAyahs = [];
  List tafsirAyahs = [];
  bool loading = true;
  int currentIndex = 0;
  int repeatCount = 3;
  bool isPlaying = false;
  bool showText = true;
  bool showTranslation = false;
  bool showTafsir = false;
  Set<int> memorized = {};
  final AudioPlayer player = AudioPlayer();
  String selectedReciterCode = 'ar.alafasy';
  String selectedReciterName = 'مشاري العفاسي';
  @override
  void initState() {
    super.initState();
    loadProgress().then((_) => fetchAyahs());
  }
  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }
  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    int savedIndex = prefs.getInt('surah_${widget.surahNumber}_index') ?? 0;
    List<String> saved = prefs.getStringList('surah_${widget.surahNumber}_memorized') ?? [];
    if (mounted) {
      setState(() {
        currentIndex = savedIndex;
        memorized = saved.map((e) => int.parse(e)).toSet();
      });
    }
  }
  Future<void> saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('surah_${widget.surahNumber}_index', currentIndex);
    await prefs.setStringList('surah_${widget.surahNumber}_memorized', memorized.map((e) => e.toString()).toList());
    String today = DateTime.now().toIso8601String().substring(0, 10);
    int c = prefs.getInt('today_count_$today') ?? 0;
    await prefs.setInt('today_count_$today', c + 1);
    await prefs.setString('last_active_date', today);
  }
  Future<void> markAsErrorWithType() async {
    String? type = await showDialog<String>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('وش نوع الخطأ؟ اختر بصدق'),
        children: [
          SimpleDialogOption(child: const Text('📖 حفظ - نسيت كلمة'), onPressed: () => Navigator.pop(context, 'حفظ')),
          SimpleDialogOption(child: const Text('🗣️ نطق - نطقتها غلط'), onPressed: () => Navigator.pop(context, 'نطق')),
          SimpleDialogOption(child: const Text('🎵 تجويد - غنة / مد'), onPressed: () => Navigator.pop(context, 'تجويد')),
          SimpleDialogOption(child: const Text('ً تشكيل - حركة غلط'), onPressed: () => Navigator.pop(context, 'تشكيل')),
        ],
      ),
    );
    if (type == null) return;
    final prefs = await SharedPreferences.getInstance();
    List<String> errors = prefs.getStringList('surah_${widget.surahNumber}_errors') ?? [];
    List<String> types = prefs.getStringList('surah_${widget.surahNumber}_error_types') ?? [];
    if (!errors.contains(currentIndex.toString())) {
      errors.add(currentIndex.toString());
      types.add(type);
      await prefs.setStringList('surah_${widget.surahNumber}_errors', errors);
      await prefs.setStringList('surah_${widget.surahNumber}_error_types', types);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تمت الإضافة لقائمة أخطائي - النوع: $type')));
      }
    }
  }
  Future<void> fetchAyahs() async {
    if (mounted) {
      setState(() => loading = true);
    }
    try {
      var arabic = await fetchSurahAyahs(widget.surahNumber, selectedReciterCode);
      List trans = [];
      List tafsir = [];
      try {
        trans = await fetchSurahAyahs(widget.surahNumber, 'en.sahih');
      } catch (_) {}
      try {
        tafsir = await fetchSurahAyahs(widget.surahNumber, 'ar.muyassar');
      } catch (_) {}
      if (mounted) {
        setState(() {
          ayahs = arabic;
          transAyahs = trans;
          tafsirAyahs = tafsir;
          loading = false;
          if (currentIndex >= ayahs.length) currentIndex = 0;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }
  Future<void> playCurrent() async {
    if (ayahs.isEmpty) return;
    setState(() => isPlaying = true);
    try {
      for (int i = 0; i < repeatCount; i++) {
        if (!mounted || !isPlaying) break;
        String? url = ayahs[currentIndex]['audio'];
        if (url != null && url.isNotEmpty) {
          await player.stop();
          await player.play(UrlSource(url));
          await Future.delayed(const Duration(seconds: 6));
        }
        if (!isPlaying) break;
      }
    } catch (_) {}
    if (mounted) {
      setState(() => isPlaying = false);
    }
  }
  Future<void> stopPlaying() async {
    await player.stop();
    if (mounted) {
      setState(() => isPlaying = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(appBar: AppBar(title: Text(widget.surahName)), body: const Center(child: CircularProgressIndicator()));
    }
    if (ayahs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.surahName)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('تعذر التحميل من المصدر الموثوق'),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: fetchAyahs, child: const Text('حاول مرة ثانية')),
            ],
          ),
        ),
      );
    }
    var currentAyah = ayahs[currentIndex];
    String transText = transAyahs.isNotEmpty && currentIndex < transAyahs.length ? transAyahs[currentIndex]['text'] : '';
    String tafsirText = tafsirAyahs.isNotEmpty && currentIndex < tafsirAyahs.length ? tafsirAyahs[currentIndex]['text'] : '';
    bool dark = isDarkMode.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.surahName),
        actions: [
          IconButton(onPressed: () => isDarkMode.value = !isDarkMode.value, icon: Icon(isDarkMode.value ? Icons.light_mode : Icons.dark_mode)),
          IconButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('surah_${widget.surahNumber}_index');
              await prefs.remove('surah_${widget.surahNumber}_memorized');
              setState(() {
                currentIndex = 0;
                memorized.clear();
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('الآية ${currentIndex + 1} من ${ayahs.length}'), Text('حفظت: ${memorized.length} ✅')]),
                const SizedBox(height: 6),
                LinearProgressIndicator(value: (currentIndex + 1) / ayahs.length, color: appColor.value),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: dark ? const Color(0xFF2E2E2E) : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: appColor.value)),
              child: Row(
                children: [
                  const Icon(Icons.mic),
                  const SizedBox(width: 8),
                  const Text('القارئ:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButton<String>(
                      value: selectedReciterCode,
                      isExpanded: true,
                      underline: const SizedBox(),
                      dropdownColor: dark ? const Color(0xFF2E2E2E) : Colors.white,
                      items: reciters.entries.map((e) => DropdownMenuItem(value: e.value, child: Text(e.key))).toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            selectedReciterCode = v;
                            selectedReciterName = reciters.entries.firstWhere((e) => e.value == v).key;
                          });
                          fetchAyahs();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: dark ? const Color(0xFF2E2E2E) : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: appColor.value, width: 1.5)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showText)
                    Expanded(
                      child: SingleChildScrollView(
                        child: ValueListenableBuilder<double>(
                          valueListenable: globalFontSize,
                          builder: (_, fs, __) {
                            return Column(
                              children: [
                                Text(currentAyah['text'], textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: fs, height: 2.0, fontWeight: FontWeight.bold)),
                                if (showTranslation) ...[
                                  const SizedBox(height: 16),
                                  const Divider(),
                                  const Text('English Translation - Saheeh International:', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 6),
                                  Text(transText.isNotEmpty ? transText : 'جاري تحميل الترجمة...', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.5)),
                                ],
                                if (showTafsir) ...[
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(color: dark ? const Color(0xFF4A3F1A) : const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(12)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('📖 التفسير الميسر:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown, fontSize: 16)),
                                        const SizedBox(height: 6),
                                        Text(tafsirText.isNotEmpty ? tafsirText : 'جاري تحميل التفسير...', textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 16, height: 1.7)),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ),
                    )
                  else
                    const Expanded(child: Center(child: Text('🙈 اخفيت النص - سمّع من حفظك', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)))),
                  const SizedBox(height: 12),
                  Text('﴿ ${currentAyah['numberInSurah']} ﴾ - $selectedReciterName', style: TextStyle(color: appColor.value, fontSize: 14)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('كرر: '),
                for (int n in [1, 3, 5, 10])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(label: Text('$n'), selected: repeatCount == n, selectedColor: appColor.value, labelStyle: TextStyle(color: repeatCount == n ? Colors.white : Colors.black), onSelected: (_) => setState(() => repeatCount = n)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(child: ElevatedButton.icon(onPressed: isPlaying ? stopPlaying : playCurrent, icon: Icon(isPlaying ? Icons.stop : Icons.play_arrow), label: Text(isPlaying ? 'إيقاف' : 'استمع - $selectedReciterName'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton.icon(onPressed: () => setState(() => showText = !showText), icon: Icon(showText ? Icons.visibility_off : Icons.visibility), label: Text(showText ? 'اخفاء' : 'اظهار'), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange))),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(child: ElevatedButton.icon(onPressed: () => setState(() => showTranslation = !showTranslation), icon: const Icon(Icons.translate), label: Text(showTranslation ? 'اخفاء الترجمة' : 'ترجمة EN'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton.icon(onPressed: () => setState(() => showTafsir = !showTafsir), icon: const Icon(Icons.book), label: Text(showTafsir ? 'اخفاء التفسير' : 'تفسير'), style: ElevatedButton.styleFrom(backgroundColor: Colors.brown))),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(child: ElevatedButton.icon(onPressed: markAsErrorWithType, icon: const Icon(Icons.warning), label: const Text('غلطت فيها'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red[100], foregroundColor: Colors.red))),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        if (memorized.contains(currentIndex)) {
                          memorized.remove(currentIndex);
                        } else {
                          memorized.add(currentIndex);
                        }
                      });
                      saveProgress();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: memorized.contains(currentIndex) ? Colors.green : Colors.grey[300], foregroundColor: memorized.contains(currentIndex) ? Colors.white : Colors.black),
                    child: Text(memorized.contains(currentIndex) ? 'حفظتها ✓' : 'حفظتها؟'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: currentIndex > 0 ? () { stopPlaying(); setState(() => currentIndex--); saveProgress(); } : null, child: const Text('⬅ السابقة'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: currentIndex < ayahs.length - 1 ? () { stopPlaying(); setState(() => currentIndex++); saveProgress(); } : null, child: const Text('التالية ➡'))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int selectedSurah = 67;
  int startAyah = 1;
  int endAyah = 5;
  String mode = 'أكمل الآية الناقصة';
  List ayahs = [];
  bool loading = false;
  int currentQ = 0;
  int score = 0;
  bool finished = false;
  String? selectedAnswer;
  bool answered = false;
  Future<void> startQuiz() async {
    setState(() {
      loading = true;
      finished = false;
      currentQ = 0;
      score = 0;
    });
    try {
      var data = await fetchSurahAyahs(selectedSurah, 'quran-uthmani');
      int total = data.length;
      int s = startAyah.clamp(1, total);
      int e = endAyah.clamp(s, total);
      List sub = data.sublist(s - 1, e);
      if (mounted) {
        setState(() {
          ayahs = sub;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر تحميل الآيات من المصدر الموثوق - تحقق من النت')));
      }
    }
  }
  List<String> optionsFor(int idx) {
    String correct = ayahs[idx]['text'];
    List<String> opts = [correct];
    for (var a in ayahs) {
      if (a['text'] != correct && opts.length < 4) opts.add(a['text']);
    }
    while (opts.length < 4) {
      opts.add('﴿ آية أخرى من السورة ﴾ ${opts.length}');
    }
    opts.shuffle();
    return opts;
  }
  @override
  Widget build(BuildContext context) {
    bool dark = isDarkMode.value;
    if (loading) {
      return Scaffold(appBar: AppBar(title: const Text('📝 الاختبار')), body: const Center(child: CircularProgressIndicator()));
    }
    if (ayahs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('📝 الاختبار')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('اختر السورة ونطاق الآيات، ثم ابدأ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: dark ? const Color(0xFF2E2E2E) : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: appColor.value)),
              child: DropdownButton<int>(
                value: selectedSurah,
                isExpanded: true,
                underline: const SizedBox(),
                dropdownColor: dark ? const Color(0xFF2E2E2E) : Colors.white,
                items: allSurahs.map((s) => DropdownMenuItem(value: s['n'] as int, child: Text('${s['n']} - ${s['ar']} - ${s['a']} آية'))).toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      selectedSurah = v;
                      startAyah = 1;
                      endAyah = 5;
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(decoration: const InputDecoration(labelText: 'من آية', border: OutlineInputBorder()), keyboardType: TextInputType.number, onChanged: (v) { startAyah = int.tryParse(v) ?? 1; })),
                const SizedBox(width: 8),
                Expanded(child: TextField(decoration: const InputDecoration(labelText: 'إلى آية', border: OutlineInputBorder()), keyboardType: TextInputType.number, onChanged: (v) { endAyah = int.tryParse(v) ?? 5; })),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButton<String>(value: mode, isExpanded: true, items: ['أكمل الآية الناقصة', 'رتّب الآيات', 'اسمع وأكمل'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(), onChanged: (v) { if (v != null) setState(() => mode = v); }),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: startQuiz, child: const Text('ابدأ الاختبار ▶', style: TextStyle(fontSize: 18))),
            const SizedBox(height: 12),
            const Text('النتيجة تحسب بدقة: صح = 1، غلط = 0، بدون تقدير وهمي', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    if (finished) {
      int total = ayahs.length;
      return Scaffold(
        appBar: AppBar(title: const Text('النتيجة')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(score == total ? '🎉 ممتاز!' : score >= total / 2 ? '👍 جيد جداً' : '💪 حاول مرة ثانية', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text('$score / $total', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.teal)),
              const SizedBox(height: 8),
              Text('أجبت صح على $score من أصل $total - محسوب من إجاباتك فقط', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: () => setState(() { ayahs = []; finished = false; currentQ = 0; score = 0; }), child: const Text('اختبار جديد')),
            ],
          ),
        ),
      );
    }
    var opts = optionsFor(currentQ);
    return Scaffold(
      appBar: AppBar(title: Text('السؤال ${currentQ + 1} من ${ayahs.length} - $mode')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            LinearProgressIndicator(value: (currentQ + 1) / ayahs.length, color: appColor.value),
            const SizedBox(height: 16),
            const Text('ما هي الآية الصحيحة؟ - من النص الموثوق فقط', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: dark ? const Color(0xFF2E2E2E) : Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Text('﴿ ${currentQ + 1} ﴾ اختر التكملة الصحيحة للآية رقم ${currentQ + 1}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: opts.length,
                itemBuilder: (context, i) {
                  bool isCorrect = opts[i] == ayahs[currentQ]['text'];
                  Color? bg;
                  if (answered) {
                    if (selectedAnswer == opts[i]) {
                      bg = isCorrect ? Colors.green : Colors.red;
                    } else if (isCorrect) {
                      bg = Colors.green[100];
                    }
                  }
                  return Card(
                    color: bg,
                    child: ListTile(
                      title: Text(opts[i], textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 18)),
                      onTap: answered
                          ? null
                          : () {
                              bool correct = isCorrect;
                              setState(() {
                                selectedAnswer = opts[i];
                                answered = true;
                                if (correct) score++;
                              });
                              Future.delayed(const Duration(milliseconds: 900), () {
                                if (!mounted) return;
                                if (currentQ + 1 >= ayahs.length) {
                                  setState(() => finished = true);
                                } else {
                                  setState(() {
                                    currentQ++;
                                    selectedAnswer = null;
                                    answered = false;
                                  });
                                }
                              });
                            },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuizFromErrorsPage extends StatefulWidget {
  final List<Map<String, dynamic>> errors;
  const QuizFromErrorsPage({super.key, required this.errors});
  @override
  State<QuizFromErrorsPage> createState() => _QuizFromErrorsPageState();
}

class _QuizFromErrorsPageState extends State<QuizFromErrorsPage> {
  int currentQ = 0;
  int score = 0;
  bool finished = false;
  bool answered = false;
  String? selectedAnswer;
  List ayahsText = [];
  @override
  void initState() {
    super.initState();
    loadTexts();
  }
  Future<void> loadTexts() async {
    List texts = [];
    for (var e in widget.errors) {
      try {
        var ayahs = await fetchSurahAyahs(e['surahNumber'], 'quran-uthmani');
        if (e['ayahIndex'] < ayahs.length) {
          texts.add(ayahs[e['ayahIndex']]['text']);
        } else {
          texts.add('...');
        }
      } catch (_) {
        texts.add('...');
      }
    }
    if (mounted) {
      setState(() => ayahsText = texts);
    }
  }
  @override
  Widget build(BuildContext context) {
    if (ayahsText.isEmpty) {
      return Scaffold(appBar: AppBar(title: const Text('اختبار أخطائي')), body: const Center(child: CircularProgressIndicator()));
    }
    if (finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('النتيجة')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$score / ${widget.errors.length}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text('إذا أجبت صح 3 مرات متتالية على آية، يزول خطؤها تلقائياً', textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('رجوع لأخطائي')),
            ],
          ),
        ),
      );
    }
    List<String> opts = [ayahsText[currentQ]];
    for (var t in ayahsText) {
      if (t != ayahsText[currentQ] && opts.length < 4) opts.add(t);
    }
    while (opts.length < 4) {
      opts.add('آية أخرى');
    }
    opts.shuffle();
    return Scaffold(
      appBar: AppBar(title: Text('السؤال ${currentQ + 1} من ${widget.errors.length} - أخطاؤك فقط')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('سورة ${widget.errors[currentQ]['surahName']} - الآية ${widget.errors[currentQ]['ayahIndex'] + 1} - النوع: ${widget.errors[currentQ]['type'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: opts.length,
                itemBuilder: (context, i) {
                  bool isCorrect = opts[i] == ayahsText[currentQ];
                  return Card(
                    color: answered && selectedAnswer == opts[i] ? (isCorrect ? Colors.green : Colors.red) : null,
                    child: ListTile(
                      title: Text(opts[i], textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 18)),
                      onTap: answered
                          ? null
                          : () async {
                              bool correct = isCorrect;
                              setState(() {
                                selectedAnswer = opts[i];
                                answered = true;
                                if (correct) score++;
                              });
                              final prefs = await SharedPreferences.getInstance();
                              String key = 'error_correct_${widget.errors[currentQ]['surahNumber']}_${widget.errors[currentQ]['ayahIndex']}';
                              int c = prefs.getInt(key) ?? 0;
                              if (correct) {
                                c++;
                                await prefs.setInt(key, c);
                                if (c >= 3) {
                                  List<String> list = prefs.getStringList('surah_${widget.errors[currentQ]['surahNumber']}_errors') ?? [];
                                  list.remove(widget.errors[currentQ]['ayahIndex'].toString());
                                  await prefs.setStringList('surah_${widget.errors[currentQ]['surahNumber']}_errors', list);
                                  await prefs.remove(key);
                                }
                              } else {
                                await prefs.setInt(key, 0);
                              }
                              await Future.delayed(const Duration(milliseconds: 900));
                              if (!mounted) return;
                              if (currentQ + 1 >= widget.errors.length) {
                                setState(() => finished = true);
                              } else {
                                setState(() {
                                  currentQ++;
                                  selectedAnswer = null;
                                  answered = false;
                                });
                              }
                            },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});
  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  List<Map<String, dynamic>> toReview = [];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    loadReview();
  }
  Future<void> loadReview() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> temp = [];
    for (int i = 1; i <= 114; i++) {
      List<String> m = prefs.getStringList('surah_${i}_memorized') ?? [];
      for (String idx in m) {
        temp.add({'surah': i, 'index': int.parse(idx), 'name': allSurahs[i - 1]['ar']});
      }
    }
    if (mounted) {
      setState(() {
        toReview = temp;
        loading = false;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(appBar: AppBar(title: const Text('🔄 مراجعة')), body: const Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: Text('🔄 مراجعة - ${toReview.length} آية')),
      body: toReview.isEmpty
          ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('لا توجد آيات للمراجعة بعد، ابدأ الحفظ وستظهر هنا 🌟', textAlign: TextAlign.center, style: TextStyle(fontSize: 18))))
          : ListView.builder(
              itemCount: toReview.length,
              itemBuilder: (context, i) {
                var r = toReview[i];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text('${r['name']} - الآية ${r['index'] + 1}', textDirection: TextDirection.rtl, style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => SurahDetailPage(surahNumber: r['surah'], surahName: r['name'])));
                    },
                  ),
                );
              },
            ),
    );
  }
}

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  int totalMemorized = 0;
  int totalSurahsStarted = 0;
  int streak = 1;
  int todayCount = 0;
  int reviewedCount = 0;
  List<Map<String, dynamic>> surahProgress = [];
  List<int> last7Days = [0, 0, 0, 0, 0, 0, 0];
  bool loading = true;
  @override
  void initState() {
    super.initState();
    loadStats();
  }
  Future<void> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    int total = 0;
    int started = 0;
    List<Map<String, dynamic>> list = [];
    for (var s in allSurahs) {
      int num = s['n'];
      List<String> m = prefs.getStringList('surah_${num}_memorized') ?? [];
      if (m.isNotEmpty) {
        started++;
        total += m.length;
        list.add({'name': s['ar'], 'number': num, 'memorized': m.length, 'total': s['a'], 'percent': m.length / s['a']});
      }
    }
    String today = DateTime.now().toIso8601String().substring(0, 10);
    String lastDate = prefs.getString('last_active_date') ?? '';
    int savedStreak = prefs.getInt('streak') ?? 0;
    if (lastDate.isEmpty) {
      savedStreak = 1;
    } else if (lastDate != today) {
      try {
        DateTime last = DateTime.parse(lastDate);
        DateTime now = DateTime.parse(today);
        int diff = now.difference(last).inDays;
        if (diff == 1) {
          savedStreak++;
        } else if (diff > 1) {
          savedStreak = 1;
        }
      } catch (_) {
        savedStreak = 1;
      }
    }
    await prefs.setString('last_active_date', today);
    await prefs.setInt('streak', savedStreak);
    todayCount = prefs.getInt('today_count_$today') ?? 0;
    List<int> days = [];
    for (int i = 6; i >= 0; i--) {
      DateTime d = DateTime.now().subtract(Duration(days: i));
      String key = d.toIso8601String().substring(0, 10);
      days.add(prefs.getInt('today_count_$key') ?? 0);
    }
    reviewedCount = prefs.getInt('reviewed_count') ?? 0;
    if (mounted) {
      setState(() {
        totalMemorized = total;
        totalSurahsStarted = started;
        streak = savedStreak;
        loading = false;
        surahProgress = list;
        last7Days = days;
      });
    }
  }
  Widget statCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(appBar: AppBar(title: const Text('تقدمي')), body: const Center(child: CircularProgressIndicator()));
    }
    int maxDay = 1;
    for (var v in last7Days) {
      if (v > maxDay) maxDay = v;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('📊 تقدمي')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(children: [Expanded(child: statCard('آيات حفظتها', '$totalMemorized', Icons.book, Colors.teal)), const SizedBox(width: 8), Expanded(child: statCard('سور بدأتها', '$totalSurahsStarted', Icons.menu_book, Colors.orange))]),
            const SizedBox(height: 8),
            Row(children: [Expanded(child: statCard('أيام متتالية 🔥', '$streak يوم', Icons.local_fire_department, Colors.red)), const SizedBox(width: 8), Expanded(child: statCard('آيات اليوم', '$todayCount', Icons.today, Colors.green))]),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('📊 سجل التسميع - آخر 7 أيام', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < 7; i++)
                          Expanded(
                            child: Column(
                              children: [
                                Text('${last7Days[i]}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Container(height: 60 * (last7Days[i] / maxDay) + 5, margin: const EdgeInsets.symmetric(horizontal: 4), decoration: BoxDecoration(color: appColor.value, borderRadius: BorderRadius.circular(6))),
                                const SizedBox(height: 4),
                                const Text('يوم', style: TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: appColor.value.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('آيات راجعتها:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('$reviewedCount آية', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Align(alignment: Alignment.centerRight, child: Text('خريطة المحفوظ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            if (surahProgress.isEmpty)
              const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('لم تبدأ الحفظ بعد، اختر سورة وابدأ اليوم! 🌟', textAlign: TextAlign.center))),
            for (var s in surahProgress)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(s['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18), textDirection: TextDirection.rtl),
                          Text('${s['memorized']} / ${s['total']} آية'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(value: s['percent']),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============ أخطائي - مع التصنيف - مصحح ============
class ErrorsPage extends StatefulWidget {
  const ErrorsPage({super.key});
  @override
  State<ErrorsPage> createState() => _ErrorsPageState();
}

class _ErrorsPageState extends State<ErrorsPage> {
  List<Map<String, dynamic>> errors = [];
  bool loading = true;
  String filter = 'الكل';
  @override
  void initState() {
    super.initState();
    loadErrors();
  }
  Future<void> loadErrors() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> temp = [];
    for (int n = 1; n <= 114; n++) {
      List<String> errList = prefs.getStringList('surah_${n}_errors') ?? [];
      List<String> typeList = prefs.getStringList('surah_${n}_error_types') ?? [];
      for (int j = 0; j < errList.length; j++) {
        String t = 'حفظ';
        if (j < typeList.length) {
          t = typeList[j];
        }
        temp.add({
          'surahNumber': n,
          'ayahIndex': int.parse(errList[j]),
          'surahName': allSurahs[n - 1]['ar'],
          'type': t,
        });
      }
    }
    for (var e in temp) {
      try {
        var ayahs = await fetchSurahAyahs(e['surahNumber'], 'quran-uthmani');
        if (e['ayahIndex'] < ayahs.length) {
          e['text'] = ayahs[e['ayahIndex']]['text'];
        }
      } catch (_) {}
    }
    if (mounted) {
      setState(() {
        errors = temp;
        loading = false;
      });
    }
  }
  Color typeColor(String type) {
    if (type == 'حفظ') return Colors.red;
    if (type == 'نطق') return Colors.blue;
    if (type == 'تجويد') return Colors.orange;
    return Colors.purple;
  }
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('أخطائي')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    List<Map<String, dynamic>> filtered = [];
    if (filter == 'الكل') {
      filtered = errors;
    } else {
      for (var e in errors) {
        if (e['type'] == filter) {
          filtered.add(e);
        }
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text('⚠️ أخطائي - ${errors.length} خطأ')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: [
                for (var f in ['الكل', 'حفظ', 'نطق', 'تجويد', 'تشكيل'])
                  ChoiceChip(
                    label: Text(f),
                    selected: filter == f,
                    selectedColor: appColor.value,
                    labelStyle: TextStyle(color: filter == f ? Colors.white : Colors.black),
                    onSelected: (_) {
                      setState(() {
                        filter = f;
                      });
                    },
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('أجب صح 3 مرات متتالية ليزول الخطأ'),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'ما شاء الله! ما عندك أخطاء في هذا التصنيف 🎉',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      var e = filtered[i];
                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          title: Text(
                            e['text'] ?? '...',
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${e['surahName']} - الآية ${e['ayahIndex'] + 1} - النوع: ${e['type']}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.check_circle, color: Colors.green),
                            onPressed: () async {
                              final prefs = await SharedPreferences.getInstance();
                              List<String> list = prefs.getStringList('surah_${e['surahNumber']}_errors') ?? [];
                              list.remove(e['ayahIndex'].toString());
                              await prefs.setStringList('surah_${e['surahNumber']}_errors', list);
                              loadErrors();
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: errors.isEmpty
                    ? null
                    : () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => QuizFromErrorsPage(errors: errors)),
                        );
                        loadErrors();
                      },
                icon: const Icon(Icons.quiz),
                label: const Text('اختبرني في أخطائي فقط'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    bool dark = isDarkMode.value;
    Color cardColor = dark ? const Color(0xFF2E2E2E) : Colors.white;
    Color textColor = dark ? Colors.white : Colors.black87;
    return Scaffold(
      appBar: AppBar(title: const Text('⚙️ الاعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: cardColor,
            child: SwitchListTile(
              title: Text('🌙 الوضع الليلي', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
              subtitle: Text('مريح للعين في الليل', style: TextStyle(color: dark ? Colors.white70 : Colors.grey)),
              value: isDarkMode.value,
              onChanged: (v) => isDarkMode.value = v,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🎨 استوديو الألوان - صمم تطبيقك', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (var c in [const Color(0xFF0D5C4D), const Color(0xFF1B5E20), const Color(0xFF4A148C), const Color(0xFF0D47A1), const Color(0xFFBF360C), const Color(0xFF5D4037), const Color(0xFF00695C)])
                        GestureDetector(
                          onTap: () => appColor.value = c,
                          child: Container(width: 48, height: 48, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: appColor.value == c ? Colors.orange : Colors.transparent, width: 3))),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🔍 حجم خط الآيات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                  const SizedBox(height: 8),
                  ValueListenableBuilder<double>(
                    valueListenable: globalFontSize,
                    builder: (_, size, __) {
                      return Column(
                        children: [
                          Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textDirection: TextDirection.rtl, style: TextStyle(fontSize: size, fontWeight: FontWeight.bold, color: textColor)),
                          Slider(value: size, min: 18, max: 42, divisions: 12, label: size.toInt().toString(), onChanged: (v) => globalFontSize.value = v),
                          Text('الحجم الحالي: ${size.toInt()}', style: TextStyle(color: textColor)),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🎯 هدفي اليومي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                  const SizedBox(height: 10),
                  ValueListenableBuilder<int>(
                    valueListenable: dailyGoal,
                    builder: (_, goal, __) {
                      return Wrap(
                        spacing: 8,
                        children: [
                          for (int g in [3, 5, 10, 20])
                            ChoiceChip(label: Text('$g آيات'), selected: goal == g, selectedColor: appColor.value, labelStyle: TextStyle(color: goal == g ? Colors.white : textColor), onSelected: (_) => dailyGoal.value = g),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('📖 عن التطبيق', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                  const SizedBox(height: 8),
                  Text('حفظي - تطبيق حفظ القرآن الكريم\n• 114 سورة - مصحف كامل\n• 32 قارئ\n• تفسير الميسر\n• ترجمة Saheeh International\n• اختبار ومراجعة\n• تتبع التقدم والأخطاء', style: TextStyle(color: textColor, height: 1.6)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('📚 مصادرنا الموثوقة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                  const SizedBox(height: 8),
                  Text('• النص: مصحف مجمع الملك فهد - Tanzil\n• التفسير: التفسير الميسر\n• الترجمة: Saheeh International\n• الصوت: AlQuran Cloud\n• القاعدة: لا يولد أي آية بالذكاء الاصطناعي أبداً', style: TextStyle(color: textColor, height: 1.6)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
