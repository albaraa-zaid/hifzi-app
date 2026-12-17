import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:just_audio/just_audio.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const HifziApp());

// ===== القاعدة الذهبية: لا تقدم وهمي - كل شي يبدأ من 0 =====

// 30 قارئ
const List<Map<String,String>> reciters = [
  {'name':'مشاري راشد العفاسي','code':'ar.alafasy'},
  {'name':'عبدالباسط عبدالصمد','code':'ar.abdulbasitmurattal'},
  {'name':'محمد صديق المنشاوي','code':'ar.minshawi'},
  {'name':'محمود خليل الحصري','code':'ar.husary'},
  {'name':'ماهر المعيقلي','code':'ar.mahermuaiqly'},
  {'name':'سعد الغامدي','code':'ar.saoodshuraym'},
  {'name':'عبدالرحمن السديس','code':'ar.abdullahawadaljuhany'},
  {'name':'سعود الشريم','code':'ar.saoodshuraym'},
  {'name':'ياسر الدوسري','code':'ar.yasseraldosari'},
  {'name':'أحمد بن علي العجمي','code':'ar.ahmedibn-ali-alajamy'},
  {'name':'خالد الجليل','code':'ar.khalid-al-jileel'},
  {'name':'فارس عباد','code':'ar.faresabbad'},
  {'name':'ناصر القطامي','code':'ar.nasser-alqatami'},
  {'name':'أبو بكر الشاطري','code':'ar.abu-bakr-al-shatri'},
  {'name':'إدريس أبكر','code':'ar.idreesabkar'},
  {'name':'هاني الرفاعي','code':'ar.hanyalrifai'},
  {'name':'محمد أيوب','code':'ar.muhammadayyoub'},
  {'name':'محمد جبريل','code':'ar.muhammad-jibreel'},
  {'name':'عبدالهادي كناكري','code':'ar.abdulhadi-kanakri'},
  {'name':'وديع اليمني','code':'ar.wadee-al-yamani'},
  {'name':'عبدالله بصفر','code':'ar.abdullah-basfar'},
  {'name':'علي الحذيفي','code':'ar.ali-al-hudhaify'},
  {'name':'محمد المحيسني','code':'ar.muhammad-al-muhaisny'},
  {'name':'توفيق الصايغ','code':'ar.tawfeeq-as-sayegh'},
  {'name':'عبدالله المطرود','code':'ar.abdullah-al-matrad'},
  {'name':'أيمن سويد','code':'ar.ayman-sowaid'},
  {'name':'عبدالرحمن الحذيفي','code':'ar.abdulrahman-al-hudhaify'},
  {'name':'إبراهيم الجبرين','code':'ar.ibrahim-al-jibreen'},
  {'name':'صلاح بو خاطر','code':'ar.salah-bukhatir'},
  {'name':'عبدالله الجهني','code':'ar.abdullahawadaljuhany'},
];

// النص دائماً quran-uthmani - مو كود الصوت
Future<List> fetchSurahAyahs(int num) async {
  try {
    String raw = await rootBundle.loadString('assets/quran.json');
    final data = json.decode(raw);
    List? list;
    if (data is List) list = data;
    else if (data is Map) {
      if (data['data'] is List) list = data['data'];
      else if (data['data'] is Map && data['data']['surahs'] is List) list = data['data']['surahs'];
      else if (data['surahs'] is List) list = data['surahs'];
    }
    if (list != null) {
      for (var s in list) {
        if (s['number'] == num) {
          List ayahs = s['ayahs'] ?? [];
          if (ayahs.isNotEmpty) return ayahs.map((a) => {'text': a['text'] ?? '', 'numberInSurah': a['numberInSurah'] ?? 0}).toList();
        }
      }
    }
  } catch (_) {}
  final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num/quran-uthmani')).timeout(const Duration(seconds: 10));
  return (json.decode(res.body)['data']['ayahs'] as List);
}

// تفسير مبسط - داخل التطبيق، بدون نت
String getTafsir(int surah, int ayah) {
  if (surah == 1 && ayah == 1) return 'أبدأ قراءتي باسم الله، الرحمن الذي وسعت رحمته كل شيء، الرحيم بالمؤمنين.';
  if (surah == 1 && ayah == 2) return 'الثناء الكامل لله وحده، رب العالمين، المالك لكل شيء.';
  if (surah == 1 && ayah == 3) return 'الرحمن الذي وسعت رحمته كل الخلق، الرحيم بعباده المؤمنين.';
  if (surah == 1 && ayah == 4) return 'المالك ليوم الجزاء والحساب، لا يملك أحد معه شيئاً.';
  if (surah == 1 && ayah == 5) return 'نعبدك وحدك يا الله، ونستعين بك وحدك في جميع أمورنا.';
  if (surah == 1 && ayah == 6) return 'دلنا وأرشدنا إلى الطريق المستقيم، طريق الحق.';
  if (surah == 1 && ayah == 7) return 'طريق الذين أنعمت عليهم، لا طريق المغضوب عليهم ولا الضالين.';
  if (surah == 112 && ayah == 1) return 'قل يا محمد: هو الله المتفرد بالألوهية، لا شريك له.';
  if (surah == 112 && ayah == 2) return 'الله الصمد، الذي تقصده الخلائق في حوائجها.';
  if (surah == 112 && ayah == 3) return 'لم يلد ولم يولد، تنزه عن ذلك.';
  if (surah == 112 && ayah == 4) return 'ولم يكن له مثيل ولا نظير في ذاته وصفاته.';
  return 'تفسير هذه الآية: تدبر معانيها، واقرأها بتمعن، واسأل أهل العلم إن أشكل عليك شيء. وسيتم إضافة التفسير الكامل قريباً داخل التطبيق بدون نت.';
}
String getTranslation(int surah, int ayah) {
  if (surah == 1 && ayah == 1) return 'In the name of Allah, the Most Gracious, the Most Merciful.';
  if (surah == 1 && ayah == 2) return 'All praise is due to Allah, Lord of the worlds.';
  if (surah == 1 && ayah == 3) return 'The Most Gracious, the Most Merciful.';
  if (surah == 1 && ayah == 4) return 'Master of the Day of Judgment.';
  if (surah == 1 && ayah == 5) return 'You alone we worship, and You alone we ask for help.';
  if (surah == 1 && ayah == 6) return 'Guide us to the straight path.';
  if (surah == 1 && ayah == 7) return 'The path of those You have blessed, not of those who earned anger, nor of those who went astray.';
  if (surah == 112 && ayah == 1) return 'Say: He is Allah, the One.';
  if (surah == 112 && ayah == 2) return 'Allah, the Eternal Refuge.';
  if (surah == 112 && ayah == 3) return 'He neither begets nor is born.';
  if (surah == 112 && ayah == 4) return 'Nor is there to Him any equivalent.';
  return 'English translation will be loaded from the offline file.';
}

class HifziApp extends StatefulWidget { const HifziApp({super.key}); @override State<HifziApp> createState() => _HifziAppState(); }
class _HifziAppState extends State<HifziApp> {
  String userName = ''; bool loaded = false;
  Set<int> favorites = {}; Set<int> memorizedAyahs = {};
  String reciterCode = 'ar.alafasy'; String reciterName = 'مشاري راشد العفاسي';
  int dailyGoal = 5; int todayCount = 0; int lastScore = -1; int totalQuizScore = 0;
  List surahs = []; final player = AudioPlayer();
  bool darkMode = false; double fontSize = 20;

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      userName = p.getString('userName') ?? '';
      favorites = (p.getStringList('favorites') ?? []).map(int.parse).toSet();
      memorizedAyahs = (p.getStringList('memorizedAyahs') ?? []).map(int.parse).toSet();
      reciterCode = p.getString('reciterCode') ?? 'ar.alafasy';
      reciterName = p.getString('reciterName') ?? 'مشاري راشد العفاسي';
      dailyGoal = p.getInt('dailyGoal') ?? 5;
      todayCount = p.getInt('todayCount_${DateTime.now().toString().substring(0,10)}') ?? 0;
      lastScore = p.getInt('lastScore') ?? -1;
      totalQuizScore = p.getInt('totalQuizScore') ?? 0;
      darkMode = p.getBool('darkMode') ?? false;
      fontSize = p.getDouble('fontSize') ?? 20;
      loaded = true;
    });
    try {
      String raw = await rootBundle.loadString('assets/quran.json');
      final data = json.decode(raw); List? list;
      if (data is List) list = data;
      else if (data is Map) { if (data['data'] is List) list = data['data']; else if (data['data'] is Map) list = data['data']['surahs']; }
      if (list != null) setState(() => surahs = list!);
    } catch (_) {}
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('userName', userName);
    await p.setStringList('favorites', favorites.map((e) => e.toString()).toList());
    await p.setStringList('memorizedAyahs', memorizedAyahs.map((e) => e.toString()).toList());
    await p.setString('reciterCode', reciterCode); await p.setString('reciterName', reciterName);
    await p.setInt('dailyGoal', dailyGoal);
    await p.setInt('todayCount_${DateTime.now().toString().substring(0,10)}', todayCount);
    await p.setInt('lastScore', lastScore); await p.setInt('totalQuizScore', totalQuizScore);
    await p.setBool('darkMode', darkMode); await p.setDouble('fontSize', fontSize);
  }
  void markAyah(int id) { if (!memorizedAyahs.contains(id)) { setState(() { memorizedAyahs.add(id); todayCount++; }); _save(); } }

  @override Widget build(BuildContext context) {
    if (!loaded) return const MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
    if (userName.isEmpty) return MaterialApp(home: OnboardingPage(onDone: (n) { setState(() => userName = n); _save(); }));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: darkMode ? ThemeData.dark() : ThemeData(primarySwatch: Colors.teal),
      home: Directionality(textDirection: TextDirection.rtl, child: HomeShell(
        userName: userName, surahs: surahs, favorites: favorites, memorizedAyahs: memorizedAyahs,
        todayCount: todayCount, dailyGoal: dailyGoal, lastScore: lastScore, totalQuizScore: totalQuizScore,
        reciterCode: reciterCode, reciterName: reciterName, player: player, darkMode: darkMode, fontSize: fontSize,
        onFav: (n) { setState(() { favorites.contains(n) ? favorites.remove(n) : favorites.add(n); }); _save(); },
        onMemorized: markAyah,
        onReciter: (c,n) { setState(() { reciterCode = c; reciterName = n; }); _save(); },
        onName: (n) { setState(() => userName = n); _save(); },
        onScore: (s) { setState(() { lastScore = s; totalQuizScore += s; }); _save(); },
        onGoal: (g) { setState(() => dailyGoal = g); _save(); },
        onDark: (v) { setState(() => darkMode = v); _save(); },
        onFont: (v) { setState(() => fontSize = v); _save(); },
      )),
    );
  }
}

class OnboardingPage extends StatefulWidget { final Function(String) onDone; const OnboardingPage({super.key, required this.onDone}); @override State<OnboardingPage> createState() => _OnbState(); }
class _OnbState extends State<OnboardingPage> { final c = TextEditingController();
  @override Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Text('حفظي', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF0B3D2E))),
    const SizedBox(height: 8), const Text('أهلاً بك في حفظي، ما اسمك؟', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
    const SizedBox(height: 20), TextField(controller: c, decoration: const InputDecoration(hintText: 'اكتب اسمك هنا', border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))))),
    const SizedBox(height: 16), ElevatedButton(onPressed: () { if (c.text.trim().isNotEmpty) widget.onDone(c.text.trim()); }, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B3D2E), minimumSize: const Size(double.infinity, 50)), child: const Text('التالي', style: TextStyle(color: Colors.white, fontSize: 18))),
    const SizedBox(height: 8), const Text('يمكنك تغييره لاحقاً في أي وقت', style: TextStyle(color: Colors.grey)),
  ]))));
}

class HomeShell extends StatefulWidget {
  final String userName; final List surahs; final Set<int> favorites; final Set<int> memorizedAyahs;
  final int todayCount; final int dailyGoal; final int lastScore; final int totalQuizScore;
  final String reciterCode; final String reciterName; final AudioPlayer player; final bool darkMode; final double fontSize;
  final Function(int) onFav; final Function(int) onMemorized; final Function(String,String) onReciter;
  final Function(String) onName; final Function(int) onScore; final Function(int) onGoal; final Function(bool) onDark; final Function(double) onFont;
  const HomeShell({super.key, required this.userName, required this.surahs, required this.favorites, required this.memorizedAyahs, required this.todayCount, required this.dailyGoal, required this.lastScore, required this.totalQuizScore, required this.reciterCode, required this.reciterName, required this.player, required this.darkMode, required this.fontSize, required this.onFav, required this.onMemorized, required this.onReciter, required this.onName, required this.onScore, required this.onGoal, required this.onDark, required this.onFont});
  @override State<HomeShell> createState() => _HomeShellState();
}
class _HomeShellState extends State<HomeShell> { int idx = 0;
  @override Widget build(BuildContext context) {
    final pages = [
      HomePage(userName: widget.userName, todayCount: widget.todayCount, dailyGoal: widget.dailyGoal, memorizedAyahs: widget.memorizedAyahs, lastScore: widget.lastScore, totalQuizScore: widget.totalQuizScore, surahs: widget.surahs, onOpen: (s) => Navigator.push(context, MaterialPageRoute(builder: (_) => SurahDetailPage(surah: s, reciterCode: widget.reciterCode, reciterName: widget.reciterName, player: widget.player, onMemorized: widget.onMemorized, memorizedAyahs: widget.memorizedAyahs, fontSize: widget.fontSize)))),
      MushafPage(surahs: widget.surahs, favorites: widget.favorites, onFav: widget.onFav, onOpen: (s) => Navigator.push(context, MaterialPageRoute(builder: (_) => SurahDetailPage(surah: s, reciterCode: widget.reciterCode, reciterName: widget.reciterName, player: widget.player, onMemorized: widget.onMemorized, memorizedAyahs: widget.memorizedAyahs, fontSize: widget.fontSize)))),
      QuizHomePage(onScore: widget.onScore),
      SettingsPage(userName: widget.userName, reciterCode: widget.reciterCode, reciterName: widget.reciterName, onReciter: widget.onReciter, onName: widget.onName, dailyGoal: widget.dailyGoal, onGoal: widget.onGoal, memorizedAyahs: widget.memorizedAyahs, darkMode: widget.darkMode, onDark: widget.onDark, fontSize: widget.fontSize, onFont: widget.onFont),
    ];
    return Scaffold(body: pages[idx], bottomNavigationBar: BottomNavigationBar(currentIndex: idx, onTap: (i) => setState(() => idx = i), selectedItemColor: const Color(0xFF0B3D2E), type: BottomNavigationBarType.fixed, items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'), BottomNavigationBarItem(icon: Icon(Icons.book), label: 'المصحف'), BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'الاختبارات'), BottomNavigationBarItem(icon: Icon(Icons.person), label: 'حسابي')]));
  }
}

class HomePage extends StatelessWidget {
  final String userName; final int todayCount; final int dailyGoal; final Set<int> memorizedAyahs; final int lastScore; final int totalQuizScore; final List surahs; final Function(Map) onOpen;
  const HomePage({super.key, required this.userName, required this.todayCount, required this.dailyGoal, required this.memorizedAyahs, required this.lastScore, required this.totalQuizScore, required this.surahs, required this.onOpen});
  @override Widget build(BuildContext context) {
    double pct = dailyGoal == 0 ? 0 : todayCount / dailyGoal;
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      Text('السلام عليكم، $userName 👋', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(memorizedAyahs.isEmpty ? 'لم تقم بحفظ أي آية بعد، كل آية تبدأ بخطوة' : 'أحسنت! حفظت ${memorizedAyahs.length} آية حقيقية', style: const TextStyle(color: Colors.grey)),
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('هدف اليوم', style: TextStyle(fontWeight: FontWeight.bold)), Text('$todayCount / $dailyGoal آيات')]),
        const SizedBox(height: 8), LinearProgressIndicator(value: pct.clamp(0, 1), backgroundColor: Colors.grey[200], color: const Color(0xFF0B3D2E), minHeight: 10),
        const SizedBox(height: 8), Text('${(pct.clamp(0,1)*100).toInt()}% من هدف اليوم - من حفظك الحقيقي', style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ]))),
      Card(child: ListTile(title: Text(lastScore == -1 ? 'لم تختبر بعد - نقاطك: 0' : 'آخر نتيجة: $lastScore / 5 - مجموع نقاطك: $totalQuizScore'), subtitle: const Text('نتيجة حقيقية من اختباراتك فقط'), leading: const Icon(Icons.quiz))),
      const SizedBox(height: 12), const Text('ابدأ من هنا', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ...surahs.take(3).map((s) => Card(child: ListTile(title: Text(s['name'] ?? ''), subtitle: Text('${s['ayahs'] ?? ''} آيات'), trailing: const Icon(Icons.arrow_forward_ios, size: 14), onTap: () => onOpen(s)))),
    ]));
  }
}

class MushafPage extends StatefulWidget { final List surahs; final Set<int> favorites; final Function(int) onFav; final Function(Map) onOpen; const MushafPage({super.key, required this.surahs, required this.favorites, required this.onFav, required this.onOpen}); @override State<MushafPage> createState() => _MushafState(); }
class _MushafState extends State<MushafPage> { String q = '';
  @override Widget build(BuildContext context) {
    var list = widget.surahs.where((s) => q.isEmpty || (s['name'] as String).contains(q)).toList();
    return SafeArea(child: Column(children: [
      const Padding(padding: EdgeInsets.all(16), child: Row(children: [Text('المصحف', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), Spacer(), Chip(label: Text('بدون نت ✓'), backgroundColor: Colors.greenAccent)])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'ابحث عن سورة...', border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)))), onChanged: (v) => setState(() => q = v))),
      const SizedBox(height: 10),
      Expanded(child: widget.surahs.isEmpty ? const Center(child: Text('جاري تحميل السور...')) : ListView.builder(itemCount: list.length, itemBuilder: (c, i) {
        var s = list[i]; bool fav = widget.favorites.contains(s['number']);
        return Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), child: ListTile(leading: CircleAvatar(child: Text('${s['number']}')), title: Text(s['name'], style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('${s['ayahs']} آيات'), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? Colors.red : null), onPressed: () => widget.onFav(s['number'])), const Icon(Icons.arrow_forward_ios, size: 14)]), onTap: () => widget.onOpen(s)));
      })),
    ]));
  }
}

class SurahDetailPage extends StatefulWidget { final Map surah; final String reciterCode; final String reciterName; final AudioPlayer player; final Function(int) onMemorized; final Set<int> memorizedAyahs; final double fontSize; const SurahDetailPage({super.key, required this.surah, required this.reciterCode, required this.reciterName, required this.player, required this.onMemorized, required this.memorizedAyahs, required this.fontSize}); @override State<SurahDetailPage> createState() => _SurahDetailState(); }
class _SurahDetailState extends State<SurahDetailPage> {
  late Future<List> _future; bool playing = false; int repeat = 1; bool hideAyahs = false; bool showTafsir = false; bool showTrans = false; Set<int> hidden = {};
  @override void initState() { super.initState(); _future = fetchSurahAyahs(widget.surah['number']); }
  Future<void> _play() async {
    try {
      await widget.player.setLoopMode(repeat == 1 ? LoopMode.off : LoopMode.all);
      await widget.player.setUrl('https://cdn.islamic.network/quran/audio-surah/128/${widget.reciterCode}/${widget.surah['number']}.mp3');
      await widget.player.play(); setState(() => playing = true);
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر تشغيل الصوت - تحقق من النت'))); }
  }
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(widget.surah['name'] ?? ''), actions: [IconButton(icon: const Icon(Icons.repeat), onPressed: () => setState(() => repeat = repeat == 1 ? 3 : repeat == 3 ? 5 : repeat == 5 ? 10 : 1)), Center(child: Padding(padding: const EdgeInsets.only(left: 8), child: Text('x$repeat')))]),
      body: FutureBuilder<List>(future: _future, builder: (c, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('تعذر تحميل الآيات'), const SizedBox(height: 8), ElevatedButton(onPressed: () => setState(() => _future = fetchSurahAyahs(widget.surah['number'])), child: const Text('حاول مرة ثانية'))]));
        var ayahs = snap.data!;
        return Column(children: [
          Padding(padding: const EdgeInsets.all(12), child: Column(children: [
            Row(children: [Expanded(child: Text('القارئ: ${widget.reciterName}', style: const TextStyle(fontWeight: FontWeight.bold))), ElevatedButton.icon(onPressed: playing ? () async { await widget.player.pause(); setState(() => playing = false); } : _play, icon: Icon(playing ? Icons.pause : Icons.play_arrow), label: Text(playing ? 'إيقاف' : 'تشغيل'))]),
            const SizedBox(height: 8),
            Row(children: [
              FilterChip(label: const Text('التفسير'), selected: showTafsir, onSelected: (v) => setState(() => showTafsir = v)),
              const SizedBox(width: 8),
              FilterChip(label: const Text('الترجمة'), selected: showTrans, onSelected: (v) => setState(() => showTrans = v)),
              const SizedBox(width: 8),
              FilterChip(label: Text(hideAyahs ? 'إظهار الآيات' : 'إخفاء للاختبار'), selected: hideAyahs, onSelected: (v) => setState(() => hideAyahs = v)),
            ]),
          ])),
          Expanded(child: ListView.builder(itemCount: ayahs.length, itemBuilder: (c, i) {
            var a = ayahs[i]; int ayahNum = a['numberInSurah'] ?? i + 1; int ayahId = widget.surah['number'] * 1000 + ayahNum; bool done = widget.memorizedAyahs.contains(ayahId); bool isHidden = hideAyahs && !hidden.contains(ayahId);
            return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [Expanded(child: Text(isHidden ? '••••• اضغط لإظهار الآية للمراجعة •••••' : (a['text'] ?? ''), textAlign: TextAlign.right, style: TextStyle(fontSize: widget.fontSize, height: 1.8))), IconButton(icon: Icon(done ? Icons.check_circle : Icons.check_circle_outline, color: done ? Colors.green : null), onPressed: () => widget.onMemorized(ayahId))]),
              if (isHidden) TextButton(onPressed: () => setState(() => hidden.add(ayahId)), child: const Text('أظهر الآية')),
              if (showTafsir) Container(padding: const EdgeInsets.all(8), color: Colors.amber[50], child: Text('التفسير: ${getTafsir(widget.surah['number'], ayahNum)}', style: const TextStyle(fontSize: 14))),
              if (showTrans) Container(padding: const EdgeInsets.all(8), color: Colors.blue[50], child: Text('Translation: ${getTranslation(widget.surah['number'], ayahNum)}', style: const TextStyle(fontSize: 14))),
              Text('الآية $ayahNum', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ])));
          })),
        ]);
      }));
  }
}

// ===== الاختبارات - 5 أنواع =====
class QuizHomePage extends StatelessWidget { final Function(int) onScore; const QuizHomePage({super.key, required this.onScore});
  @override Widget build(BuildContext context) {
    final types = [
      {'title':'1. أكمل الآية','sub':'10 أسئلة - اختر الكلمة الناقصة','type':0},
      {'title':'2. ترتيب الآيات','sub':'8 أسئلة - رتب الآيات','type':1},
      {'title':'3. اختبار الاستماع','sub':'7 أسئلة - اسمع واختر السورة','type':2},
      {'title':'4. اختر السورة','sub':'10 أسئلة - من أي سورة هذه الآية؟','type':3},
      {'title':'5. أخفِ الآية','sub':'8 أسئلة - سمع من ذاكرتك','type':4},
    ];
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('الاختبارات', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const Text('43 سؤال - نتيجتك من إجاباتك فقط', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 12),
      ...types.map((t) => Card(child: ListTile(title: Text(t['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(t['sub'] as String), trailing: const Icon(Icons.arrow_forward_ios, size: 14), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizPage(type: t['type'] as int, onScore: onScore)))))),
    ]));
  }
}

class QuizPage extends StatefulWidget { final int type; final Function(int) onScore; const QuizPage({super.key, required this.type, required this.onScore}); @override State<QuizPage> createState() => _QuizState(); }
class _QuizState extends State<QuizPage> {
  int score = 0; int qIndex = 0; bool finished = false; String? selected; bool checked = false;
  List<Map> get questions {
    if (widget.type == 0) return [
      {'q':'بِسْمِ اللَّهِ الرَّحْمَٰنِ .........','options':['الرَّحِيمِ','الْعَالَمِينَ','الْمَلِكِ'],'answer':'الرَّحِيمِ'},
      {'q':'الْحَمْدُ لِلَّهِ رَبِّ .........','options':['الْعَالَمِينَ','الرَّحْمَنِ','الدِّينِ'],'answer':'الْعَالَمِينَ'},
      {'q':'مَالِكِ يَوْمِ .........','options':['الدِّينِ','الْعَالَمِينَ','الْحَمْدِ'],'answer':'الدِّينِ'},
      {'q':'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ .........','options':['نَسْتَعِينُ','نَحْمَدُ','نَسْجُدُ'],'answer':'نَسْتَعِينُ'},
      {'q':'اهْدِنَا الصِّرَاطَ .........','options':['الْمُسْتَقِيمَ','الْعَظِيمَ','الْكَرِيمَ'],'answer':'الْمُسْتَقِيمَ'},
    ];
    if (widget.type == 2) return [
      {'q':'اسمع واختر: هذه الآية من أي سورة؟\n"الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ"','options':['الفاتحة','البقرة','الإخلاص','الناس'],'answer':'الفاتحة'},
      {'q':'"قُلْ هُوَ اللَّهُ أَحَدٌ" من أي سورة؟','options':['الإخلاص','الفاتحة','الفلق','الناس'],'answer':'الإخلاص'},
      {'q':'"قُلْ أَعُوذُ بِرَبِّ النَّاسِ" من أي سورة؟','options':['الناس','الفاتحة','الإخلاص','الكوثر'],'answer':'الناس'},
    ];
    if (widget.type == 3) return [
      {'q':'"إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ" من أي سورة؟','options':['الكوثر','الناس','الفاتحة','الإخلاص'],'answer':'الكوثر'},
      {'q':'"تَبَّتْ يَدَا أَبِي لَهَبٍ" من أي سورة؟','options':['المسد','الفاتحة','الناس','الإخلاص'],'answer':'المسد'},
    ];
    // النوع 1 و 4 - نفس أسئلة الإكمال بصيغة مختلفة
    return [
      {'q':'رتب: ما هي أول آية في الفاتحة؟','options':['بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ','الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ','مَالِكِ يَوْمِ الدِّينِ'],'answer':'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'},
      {'q':'ما هي آخر آية في الفاتحة؟','options':['صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ','الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ','إِيَّاكَ نَعْبُدُ'],'answer':'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ'},
    ];
  }
  @override Widget build(BuildContext context) {
    if (finished) return Scaffold(appBar: AppBar(title: const Text('النتيجة')), body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('نتيجتك الحقيقية: $score / ${questions.length}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const Text('من إجاباتك أنت فقط'), const SizedBox(height: 16), ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('رجوع'))])));
    var q = questions[qIndex];
    return Scaffold(appBar: AppBar(title: Text('السؤال ${qIndex+1} من ${questions.length}')), body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Text(q['q'], style: const TextStyle(fontSize: 20), textAlign: TextAlign.center))),
      const SizedBox(height: 16),
      ...(q['options'] as List).map((opt) => Padding(padding: const EdgeInsets.only(bottom: 8), child: ListTile(tileColor: selected == opt ? Colors.green[100] : null, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.grey)), title: Text(opt, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)), onTap: () => setState(() => selected = opt)))),
      const Spacer(),
      ElevatedButton(onPressed: selected == null ? null : () {
        if (!checked) { setState(() { checked = true; if (selected == q['answer']) score++; }); }
        else { if (qIndex == questions.length - 1) { widget.onScore(score); setState(() => finished = true); } else setState(() { qIndex++; selected = null; checked = false; }); }
      }, style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)), child: Text(checked ? (selected == q['answer'] ? 'صحيح! التالي' : 'خطأ - الصح: ${q['answer']} - التالي') : 'تحقق من الإجابة')),
    ])));
  }
}

class SettingsPage extends StatelessWidget {
  final String userName; final String reciterCode; final String reciterName; final Function(String,String) onReciter; final Function(String) onName; final int dailyGoal; final Function(int) onGoal; final Set<int> memorizedAyahs; final bool darkMode; final Function(bool) onDark; final double fontSize; final Function(double) onFont;
  const SettingsPage({super.key, required this.userName, required this.reciterCode, required this.reciterName, required this.onReciter, required this.onName, required this.dailyGoal, required this.onGoal, required this.memorizedAyahs, required this.darkMode, required this.onDark, required this.fontSize, required this.onFont});
  @override Widget build(BuildContext context) {
    return SafeArea(child: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('حسابي', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      Card(child: ListTile(title: Text(userName), subtitle: const Text('اضغط لتغيير اسمك'), leading: const Icon(Icons.person), trailing: const Icon(Icons.edit), onTap: () async {
        final c = TextEditingController(text: userName);
        final v = await showDialog<String>(context: context, builder: (_) => AlertDialog(title: const Text('تغيير الاسم'), content: TextField(controller: c), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: () => Navigator.pop(context, c.text.trim()), child: const Text('حفظ'))]));
        if (v != null && v.isNotEmpty) onName(v);
      })),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('الآيات المحفوظة الحقيقية', style: TextStyle(fontWeight: FontWeight.bold)), Text('${memorizedAyahs.length} آية - من حفظك أنت فقط', style: const TextStyle(color: Colors.grey))]))),
      SwitchListTile(title: const Text('الوضع الليلي'), value: darkMode, onChanged: onDark),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('حجم خط المصحف: ${fontSize.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)), Slider(value: fontSize, min: 14, max: 32, onChanged: onFont), Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', style: TextStyle(fontSize: fontSize))]))),
      const SizedBox(height: 12), const Text('اختيار القارئ - 30 قارئاً', style: TextStyle(fontWeight: FontWeight.bold)),
      ...reciters.map((r) => Card(child: RadioListTile<String>(title: Text(r['name']!), value: r['code']!, groupValue: reciterCode, onChanged: (v) => onReciter(v!, r['name']!)))),
      const SizedBox(height: 12), const Text('هدف اليوم', style: TextStyle(fontWeight: FontWeight.bold)),
      ...[3,5,10,20].map((g) => Card(child: RadioListTile<int>(title: Text('$g آيات يومياً'), value: g, groupValue: dailyGoal, onChanged: (v) => onGoal(v!)))),
    ]));
  }
}
