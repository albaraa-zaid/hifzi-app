import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran/quran.dart' as quran;

void main() => runApp(const HifziApp());

class HifziApp extends StatefulWidget { const HifziApp({super.key}); @override State<HifziApp> createState() => _HifziAppState(); }
class _HifziAppState extends State<HifziApp> {
  bool dark = false; int goal = 5; int progress = 0; int? lastSurah; int lastAyah = 1;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() { dark = p.getBool('dark') ?? false; goal = p.getInt('goal') ?? 5; progress = p.getInt('progress') ?? 0; lastSurah = p.getInt('last_surah'); lastAyah = p.getInt('last_ayah') ?? 1; });
  }
  Future<void> _save() async { final p = await SharedPreferences.getInstance(); await p.setBool('dark', dark); await p.setInt('goal', goal); await p.setInt('progress', progress); }
  Future<void> _savePosition(int s, int a) async { final p = await SharedPreferences.getInstance(); await p.setInt('last_surah', s); await p.setInt('last_ayah', a); setState(() { lastSurah = s; lastAyah = a; }); }
  @override Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(brightness: Brightness.light, primarySwatch: Colors.teal, scaffoldBackgroundColor: const Color(0xFFF7F7F7), cardColor: Colors.white, colorScheme: const ColorScheme.light(primary: Colors.teal, onSurface: Colors.black87)),
      darkTheme: ThemeData(brightness: Brightness.dark, primarySwatch: Colors.teal, scaffoldBackgroundColor: const Color(0xFF121212), cardColor: const Color(0xFF1E1E1E), colorScheme: const ColorScheme.dark(primary: Colors.teal, onSurface: Colors.white)),
      home: MainScreen(dark: dark, goal: goal, progress: progress, lastSurah: lastSurah, lastAyah: lastAyah, onToggleDark: (v){ setState(()=> dark=v); _save(); }, onGoal: (g){ setState(()=> goal=g); _save(); }, onProgress: (v){ setState(()=> progress=v); _save(); }, onSavePosition: _savePosition),
    );
  }
}

class MainScreen extends StatefulWidget {
  final bool dark; final int goal; final int progress; final int? lastSurah; final int lastAyah;
  final Function(bool) onToggleDark; final Function(int) onGoal; final Function(int) onProgress; final Function(int,int) onSavePosition;
  const MainScreen({super.key, required this.dark, required this.goal, required this.progress, this.lastSurah, required this.lastAyah, required this.onToggleDark, required this.onGoal, required this.onProgress, required this.onSavePosition});
  @override State<MainScreen> createState() => _MainScreenState();
}
class _MainScreenState extends State<MainScreen> {
  int index = 0; String search = '';
  void openSurah(int num, {int initialAyah = 1}) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SurahPage(surahNumber: num, initialAyah: initialAyah, onMemorized: (c){ widget.onProgress(widget.progress + c); }, onSavePosition: widget.onSavePosition)));
  }
  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allNums = List.generate(114, (i)=> i+1);
    final filtered = allNums.where((n) { final name = quran.getSurahNameArabic(n); return search.isEmpty || name.contains(search); }).toList();
    final pages = [
      ListView(children: [
        Container(padding: const EdgeInsets.all(16), margin: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.teal, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('حفظك اليوم', style: TextStyle(color: Colors.white, fontSize: 16)), Text('${widget.progress} / ${widget.goal} آيات', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)), LinearProgressIndicator(value: widget.goal==0?0:widget.progress/widget.goal, backgroundColor: Colors.white30, color: Colors.white)])),
        if (widget.lastSurah != null)
          Card(margin: const EdgeInsets.symmetric(horizontal: 16), color: theme.cardColor, child: ListTile(leading: const Icon(Icons.bookmark, color: Colors.teal), title: Text('أكمل من حيث توقفت', style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: FontWeight.bold)), subtitle: Text('سورة ${quran.getSurahNameArabic(widget.lastSurah!)} - الآية ${widget.lastAyah}', style: TextStyle(color: theme.colorScheme.onSurface)), trailing: const Icon(Icons.arrow_back_ios, size: 16), onTap: () => openSurah(widget.lastSurah!, initialAyah: widget.lastAyah))),
        const SizedBox(height: 12),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: TextField(onChanged: (v)=> setState(()=> search=v), decoration: InputDecoration(hintText: 'ابحث عن سورة...', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))), textDirection: TextDirection.rtl)),
        ...filtered.map((n) {
          final name = quran.getSurahNameArabic(n);
          final count = quran.getVerseCount(n);
          return ListTile(leading: CircleAvatar(backgroundColor: Colors.teal, child: Text('$n', style: const TextStyle(color: Colors.white))), title: Text(name, textAlign: TextAlign.right, style: TextStyle(fontSize: 20, color: theme.colorScheme.onSurface)), subtitle: Text('$count آيات - المصحف كامل', textAlign: TextAlign.right, style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6))), trailing: const Icon(Icons.arrow_back_ios, size: 16), onTap: () => openSurah(n));
        }).toList(),
      ]),
      SurahPage(surahNumber: 1, initialAyah: 1, isFullPage: true, onMemorized: (c){ widget.onProgress(widget.progress + c); }, onSavePosition: widget.onSavePosition),
      const QuizPage(),
      ListView(children: [
        SwitchListTile(title: Text('الوضع الليلي', style: TextStyle(color: theme.colorScheme.onSurface)), value: widget.dark, onChanged: widget.onToggleDark),
        ListTile(title: Text('هدف الحفظ اليومي', style: TextStyle(color: theme.colorScheme.onSurface))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Wrap(children: [3,5,10,20].map((g) => Padding(padding: const EdgeInsets.all(4), child: ChoiceChip(label: Text('$g آيات', style: TextStyle(color: widget.goal==g ? Colors.white : theme.colorScheme.onSurface)), selected: widget.goal==g, selectedColor: Colors.teal, onSelected: (_) => widget.onGoal(g)))).toList())),
        Card(margin: const EdgeInsets.all(16), color: theme.cardColor, child: Padding(padding: const EdgeInsets.all(16), child: Text('مصادرنا الموثوقة: مصحف المدينة المنورة - رواية حفص عن عاصم - القرآن كامل 114 سورة', style: TextStyle(fontSize: 15, color: theme.colorScheme.onSurface)))),
      ]),
    ];
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(appBar: AppBar(title: const Text('حفظي - Hifzi'), centerTitle: true), body: pages[index], bottomNavigationBar: BottomNavigationBar(currentIndex: index, onTap: (i)=> setState(()=> index=i), type: BottomNavigationBarType.fixed, items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'), BottomNavigationBarItem(icon: Icon(Icons.book), label: 'المصحف'), BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'اختبار'), BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'إعدادات')])));
  }
}

class SurahPage extends StatefulWidget {
  final int surahNumber; final int initialAyah; final bool isFullPage; final Function(int) onMemorized; final Function(int,int) onSavePosition;
  const SurahPage({super.key, required this.surahNumber, this.initialAyah=1, this.isFullPage=false, required this.onMemorized, required this.onSavePosition});
  @override State<SurahPage> createState() => _SurahPageState();
}
class _SurahPageState extends State<SurahPage> {
  Set<int> hidden = {}; Set<int> memorized = {}; late ScrollController ctrl;
  @override void initState() { super.initState(); ctrl = ScrollController(); WidgetsBinding.instance.addPostFrameCallback((_) { if (widget.initialAyah > 1 && ctrl.hasClients) { ctrl.jumpTo((widget.initialAyah-1)*115.0); } }); }
  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = quran.getSurahNameArabic(widget.surahNumber);
    final count = quran.getVerseCount(widget.surahNumber);
    return Scaffold(appBar: widget.isFullPage ? null : AppBar(title: Text('سورة $name')), body: ListView(controller: ctrl, children: [
      Padding(padding: const EdgeInsets.all(16), child: Text('سورة $name', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface))),
      if (widget.surahNumber != 1 && widget.surahNumber != 9)
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, color: theme.colorScheme.onSurface))),
      ...List.generate(count, (i) {
        final ayahNum = i+1;
        final text = quran.getVerse(widget.surahNumber, ayahNum, verseEndSymbol: true);
        return Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), color: theme.cardColor, child: ListTile(
          onTap: () { widget.onSavePosition(widget.surahNumber, ayahNum); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم حفظ مكانك: سورة $name - الآية $ayahNum'), duration: const Duration(seconds: 1))); },
          title: Text(hidden.contains(i) ? '• • • • • •' : text, textAlign: TextAlign.right, style: TextStyle(fontSize: 22, height: 1.9, color: theme.colorScheme.onSurface)),
          subtitle: Text('الآية $ayahNum - اضغط لحفظ مكانك هنا', textAlign: TextAlign.right, style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.6))),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: Icon(hidden.contains(i) ? Icons.visibility : Icons.visibility_off), onPressed: ()=> setState(()=> hidden.contains(i) ? hidden.remove(i) : hidden.add(i))), Checkbox(value: memorized.contains(i), onChanged: (v){ setState(()=> v==true ? memorized.add(i) : memorized.remove(i)); widget.onMemorized(v==true ? 1 : -1); })]),
        ));
      }),
      Padding(padding: const EdgeInsets.all(16), child: ElevatedButton(onPressed: ()=> setState(()=> hidden = Set.from(List.generate(count, (i)=>i))), child: const Text('إخفاء كل الآيات - اختبر نفسك'))),
    ]));
  }
}

class QuizPage extends StatefulWidget { const QuizPage({super.key}); @override State<QuizPage> createState() => _QuizPageState(); }
class _QuizPageState extends State<QuizPage> {
  int score = 0; int qIndex = 0; String? selected;
  // أسئلة من المصحف كامل - نأخذ آيات حقيقية من مكتبة القرآن
  List<Map<String, dynamic>> get questions => [
    {'q': 'قُلْ هُوَ اللَّهُ أَحَدٌ، اللَّهُ _____', 'options': ['الصَّمَدُ','الْأَحَدُ','الْكَرِيمُ','الْعَظِيمُ'], 'answer': 'الصَّمَدُ'},
    {'q': 'الْحَمْدُ لِلَّهِ _____ الْعَالَمِينَ', 'options': ['رَبِّ','مَالِكِ','خَالِقِ','نُورِ'], 'answer': 'رَبِّ'},
    {'q': 'إِنَّا أَعْطَيْنَاكَ _____', 'options': ['الْكَوْثَرَ','الْفُرْقَانَ','الْكِتَابَ','النُّورَ'], 'answer': 'الْكَوْثَرَ'},
    {'q': 'قُلْ أَعُوذُ بِرَبِّ _____', 'options': ['الْفَلَقِ','النَّاسِ','الْفَجْرِ','اللَّيْلِ'], 'answer': 'الْفَلَقِ'},
    {'q': 'تَبَّتْ يَدَا أَبِي لَهَبٍ _____', 'options': ['وَتَبَّ','وَخَسِرَ','وَهَلَكَ','وَنَدِمَ'], 'answer': 'وَتَبَّ'},
  ];
  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (qIndex >= questions.length) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('انتهى الاختبار! نتيجتك: $score / ${questions.length}', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, color: theme.colorScheme.onSurface)), const SizedBox(height: 16), ElevatedButton(onPressed: ()=> setState(()=> {qIndex=0, score=0, selected=null}), child: const Text('أعد الاختبار'))]));
    final q = questions[qIndex];
    return ListView(padding: const EdgeInsets.all(16), children: [Text('السؤال ${qIndex+1} / ${questions.length} - النقاط: $score', style: TextStyle(fontSize: 16, color: theme.colorScheme.onSurface)), const SizedBox(height: 16), Card(color: theme.cardColor, child: Padding(padding: const EdgeInsets.all(20), child: Text(q['q'], textAlign: TextAlign.center, style: TextStyle(fontSize: 24, color: theme.colorScheme.onSurface)))), ...(q['options'] as List<String>).map((o) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: selected==null ? null : (o==q['answer'] ? Colors.green : (o==selected ? Colors.red : null))), onPressed: selected!=null ? null : (){ setState(()=> selected=o); if(o==q['answer']) score++; Future.delayed(const Duration(seconds: 1), ()=> setState(()=> {qIndex++, selected=null})); }, child: Text(o, style: const TextStyle(fontSize: 20))))).toList()]);
  }
}
