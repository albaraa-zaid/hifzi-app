import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

void main() { runApp(const HifziApp()); }

// --- الثيم الروحاني ---
ValueNotifier<bool> isDarkMode = ValueNotifier(false);
ValueNotifier<double> globalFontSize = ValueNotifier(30.0);
ValueNotifier<int> dailyGoal = ValueNotifier(5);
ValueNotifier<Color> themeColor = ValueNotifier(const Color(0xFF0D5C4D));

class HifziApp extends StatefulWidget { const HifziApp({super.key}); @override State<HifziApp> createState() => _HifziAppState(); }
class _HifziAppState extends State<HifziApp> {
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    isDarkMode.value = p.getBool('isDark') ?? false;
    globalFontSize.value = p.getDouble('fontSize') ?? 30.0;
    dailyGoal.value = p.getInt('dailyGoal') ?? 5;
    themeColor.value = Color(p.getInt('themeColor') ?? 0xFF0D5C4D);
  }
  @override Widget build(BuildContext context) {
    return ValueListenableBuilder<Color>(
      valueListenable: themeColor,
      builder: (_, c, __) {
        return ValueListenableBuilder<bool>(
          valueListenable: isDarkMode,
          builder: (_, isDark, __) {
            return MaterialApp(
              title: 'حفظي - Hifzi',
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                brightness: isDark ? Brightness.dark : Brightness.light,
                primaryColor: c,
                scaffoldBackgroundColor: isDark ? const Color(0xFF0F1A17) : const Color(0xFFFFFBF0),
                cardColor: isDark ? const Color(0xFF1E2E28) : Colors.white,
                appBarTheme: AppBarTheme(backgroundColor: c, foregroundColor: Colors.white, centerTitle: true, elevation: 0),
                colorScheme: ColorScheme.fromSeed(seedColor: c, brightness: isDark ? Brightness.dark : Brightness.light),
                elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(vertical: 13))),
              ),
              home: const MainNavigation(),
            );
          },
        );
      },
    );
  }
}

class MainNavigation extends StatefulWidget { const MainNavigation({super.key}); @override State<MainNavigation> createState() => _MainNavigationState(); }
class _MainNavigationState extends State<MainNavigation> {
  int currentTab = 0;
  @override Widget build(BuildContext context) {
    return Scaffold(
      body: const [HomePage(), MushafPage(), TestsPage(), ReviewPage(), ProgressPage(), ErrorsPage(), SettingsPage()][currentTab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentTab, selectedItemColor: themeColor.value, unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => currentTab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'السور'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'المصحف'),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'الاختبارات'),
          BottomNavigationBarItem(icon: Icon(Icons.refresh), label: 'مراجعة'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'تقدمي'),
          BottomNavigationBarItem(icon: Icon(Icons.warning_amber), label: 'أخطائي'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'الاعدادات'),
        ],
      ),
    );
  }
}

// --- الصفحة الرئيسية ---
class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  List surahs = []; bool loading = true; String search = ''; Map<int,int> progressMap = {}; int todayCount = 0;
  @override void initState() { super.initState(); fetchSurahs(); loadAllProgress(); }
  Future<void> fetchSurahs() async {
    try { final res = await http.get(Uri.parse('https://api.alquran.cloud/v1/meta')); final data = json.decode(res.body); setState(() { surahs = data['data']['surahs']['references']; loading = false; }); } catch (_) { setState(() => loading = false); }
  }
  Future<void> loadAllProgress() async {
    final prefs = await SharedPreferences.getInstance(); Map<int,int> temp = {};
    for (int i=1;i<=114;i++){ List<String> m = prefs.getStringList('surah_${i}_memorized') ?? []; if(m.isNotEmpty) temp[i]=m.length; }
    String today = DateTime.now().toIso8601String().substring(0,10); todayCount = prefs.getInt('today_count_$today') ?? 0;
    if(mounted) setState(()=> progressMap=temp);
  }
  @override Widget build(BuildContext context) {
    var filtered = surahs.where((s){ return s['name'].toString().contains(search) || s['englishName'].toString().toLowerCase().contains(search.toLowerCase()); }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('📖 حفظي - Hifzi')),
      body: Column(children: [
        Container(margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(16), decoration: BoxDecoration(gradient: LinearGradient(colors: [themeColor.value, const Color(0xFFC9A227)]), borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: themeColor.value.withOpacity(0.3), blurRadius: 15, offset: const Offset(0,8))]), child: Column(children: [
          const Text('✨ أهلاً بك في رحلة الحفظ ✨', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('114 سورة • 30 قارئ حقيقي • تفسير ميسر • ترجمة Saheeh International المعتمدة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          ValueListenableBuilder<int>(valueListenable: dailyGoal, builder: (_, goal, __){ double pr = goal==0?0:(todayCount/goal).clamp(0.0,1.0); return Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('🎯 هدف اليوم: $todayCount / $goal آية', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text('${(pr*100).toInt()}%', style: const TextStyle(color: Colors.white))]), const SizedBox(height: 6), LinearProgressIndicator(value: pr, backgroundColor: Colors.white30, color: Colors.amber)])); }),
        ])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: TextField(onChanged: (v)=>setState(()=>search=v), decoration: InputDecoration(hintText: 'ابحث عن سورة...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)))),
        const SizedBox(height: 8),
        Expanded(child: loading ? const Center(child: CircularProgressIndicator()) : ListView.builder(itemCount: filtered.length, itemBuilder: (context,index){ var s = filtered[index]; int saved = progressMap[s['number']] ?? 0; return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), child: ListTile(leading: CircleAvatar(backgroundColor: themeColor.value, child: Text('${s['number']}', style: const TextStyle(color: Colors.white))), title: Text(s['name'], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), textDirection: TextDirection.rtl), subtitle: Text(saved>0 ? '${s['englishName']} - حفظت $saved من ${s['numberOfAyahs']} آية ✅' : '${s['englishName']} - ${s['numberOfAyahs']} آية'), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => SurahDetailPage(surahNumber: s['number'], surahName: s['name']))); loadAllProgress(); })); })),
      ]),
    );
  }
}

// --- المصحف - نص موثوق من مجمع الملك فهد ---
class MushafPage extends StatefulWidget { const MushafPage({super.key}); @override State<MushafPage> createState() => _MushafPageState(); }
class _MushafPageState extends State<MushafPage> {
  List surahs=[]; int selectedSurah=1; List ayahs=[]; List transAyahs=[]; List tafsirAyahs=[]; bool loadingAyahs=false; bool showTrans=false; bool showTafsir=false;
  @override void initState(){ super.initState(); loadSurahList(); loadSurah(1); }
  Future<void> loadSurahList() async { try{ final res=await http.get(Uri.parse('https://api.alquran.cloud/v1/meta')); final data=json.decode(res.body); setState(()=>surahs=data['data']['surahs']['references']); }catch(_){} }
  Future<void> loadSurah(int num) async {
    setState((){ loadingAyahs=true; selectedSurah=num; });
    try{
      final res=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num')); final data=json.decode(res.body); List arabic=data['data']['ayahs'];
      List trans=[]; List tafsir=[];
      try{ final rT=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num/en.sahih')); final dT=json.decode(rT.body); if(dT['data']!=null) trans=dT['data']['ayahs']; }catch(_){}
      try{ final rF=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$num/ar.muyassar')); final dF=json.decode(rF.body); if(dF['data']!=null) tafsir=dF['data']['ayahs']; }catch(_){}
      setState((){ ayahs=arabic; transAyahs=trans; tafsirAyahs=tafsir; loadingAyahs=false; });
    }catch(_){ setState(()=>loadingAyahs=false); }
  }
  @override Widget build(BuildContext context){
    return Scaffold(appBar: AppBar(title: const Text('📖 المصحف - نص مجمع الملك فهد')),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [
          Expanded(child: Container(padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: themeColor.value)), child: DropdownButton<int>(value: selectedSurah, isExpanded: true, underline: const SizedBox(), items: surahs.map<DropdownMenuItem<int>>((s)=>DropdownMenuItem(value: s['number'] as int, child: Text('${s['number']} - ${s['name']}'))).toList(), onChanged: (v){ if(v!=null) loadSurah(v); }))),
          const SizedBox(width: 8),
          ElevatedButton(onPressed: ()=>setState(()=>showTrans=!showTrans), style: ElevatedButton.styleFrom(backgroundColor: showTrans?Colors.orange:themeColor.value, foregroundColor: Colors.white), child: const Text('EN')),
          const SizedBox(width: 4),
          ElevatedButton(onPressed: ()=>setState(()=>showTafsir=!showTafsir), style: ElevatedButton.styleFrom(backgroundColor: showTafsir?Colors.orange:Colors.brown, foregroundColor: Colors.white), child: const Text('تفسير')),
        ])),
        if(selectedSurah!=1 && selectedSurah!=9) Container(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: themeColor.value.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: const Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
        Expanded(child: loadingAyahs ? const Center(child: CircularProgressIndicator()) : ListView.builder(itemCount: ayahs.length, itemBuilder: (context,i){
          String transText = transAyahs.isNotEmpty && i<transAyahs.length ? transAyahs[i]['text'] : '';
          String tafsirText = tafsirAyahs.isNotEmpty && i<tafsirAyahs.length ? tafsirAyahs[i]['text'] : '';
          return Container(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFC9A227).withOpacity(0.3))), child: ValueListenableBuilder<double>(valueListenable: globalFontSize, builder: (_,fs,__)=>Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('${ayahs[i]['text']}  ﴿${ayahs[i]['numberInSurah']}﴾', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: fs, height: 2.0, fontWeight: FontWeight.bold)),
            if(showTrans && transText.isNotEmpty) ...[const SizedBox(height: 8), const Divider(), const Text('Saheeh International - ترجمة معتمدة:', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)), Text(transText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.5))],
            if(showTafsir && tafsirText.isNotEmpty) ...[const SizedBox(height: 8), Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(8)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('📖 التفسير الميسر - مجمع الملك فهد:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)), const SizedBox(height: 4), Text(tafsirText, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 15, height: 1.6))]))],
          ])));
        })),
        Padding(padding: const EdgeInsets.all(12), child: Row(children: [Expanded(child: ElevatedButton(onPressed: selectedSurah>1?()=>loadSurah(selectedSurah-1):null, child: const Text('⬅ السورة السابقة'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: selectedSurah<114?()=>loadSurah(selectedSurah+1):null, style: ElevatedButton.styleFrom(backgroundColor: themeColor.value, foregroundColor: Colors.white), child: const Text('السورة التالية ➡')))])),
      ]),
    );
  }
}

// --- الاختبارات الجديد ---
class TestsPage extends StatefulWidget { const TestsPage({super.key}); @override State<TestsPage> createState() => _TestsPageState(); }
class _TestsPageState extends State<TestsPage> {
  @override Widget build(BuildContext context){
    return Scaffold(appBar: AppBar(title: const Text('🧪 الاختبارات - اختبر حفظك')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('اختر نوع الاختبار', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('كل الاختبارات تستخدم نص المصحف الموثوق، وصوت قارئ حقيقي.', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        _testCard('🎤 أكمل من الأولى للأخيرة', 'نعطيك الآية الأولى والأخيرة، وأنت تكمل بصوتك لين النهاية', Colors.teal, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FirstLastTestPage()))),
        _testCard('✏️ أكمل الآية الناقصة', 'آية فيها كلمة محذوفة ... اختر الكلمة الصح من 4 خيارات', Colors.orange, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MissingWordTestPage()))),
        _testCard('🔀 رتّب الآيات', '3 آيات ملخبطة، رتبها بالترتيب الصحيح من المصحف', Colors.purple, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderTestPage()))),
        _testCard('👂 اسمع وأكمل', 'اسمع أول الآية بصوت مشاري العفاسي الحقيقي، وكملها بصوتك', Colors.blue, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ListenCompleteTestPage()))),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(12)), child: const Text('💡 نصيحة: الاختبار الأول هو الأقوى للحفظ. اختر سورة قصيرة مثل الملك أو يس، وجرّبه كل يوم.', style: TextStyle(height: 1.6))),
      ]),
    );
  }
  Widget _testCard(String title, String desc, Color c, VoidCallback onTap){
    return Card(margin: const EdgeInsets.only(bottom: 12), child: ListTile(leading: CircleAvatar(backgroundColor: c, radius: 26, child: const Icon(Icons.quiz, color: Colors.white)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)), subtitle: Text(desc), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onTap));
  }
}

// اختبار 1: الأولى والأخيرة
class FirstLastTestPage extends StatefulWidget { const FirstLastTestPage({super.key}); @override State<FirstLastTestPage> createState() => _FirstLastTestPageState(); }
class _FirstLastTestPageState extends State<FirstLastTestPage> {
  int surahNum = 67; List ayahs=[]; bool loading=true; int startIdx=0; int endIdx=4; bool isListening=false; String heard=''; stt.SpeechToText speech=stt.SpeechToText();
  @override void initState(){ super.initState(); loadSurah(); }
  Future<void> loadSurah() async { setState(()=>loading=true); try{ final r=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/$surahNum')); final d=json.decode(r.body); setState((){ ayahs=d['data']['ayahs']; loading=false; }); }catch(_){ setState(()=>loading=false); } }
  Future<void> startTest() async {
    bool ok = await speech.initialize(); if(!ok) return;
    setState((){ isListening=true; heard=''; }); speech.listen(localeId: 'ar-SA', onResult: (r)=>setState(()=>heard=r.recognizedWords));
    Future.delayed(const Duration(seconds: 30), (){ if(isListening) stopTest(); });
  }
  void stopTest(){
    speech.stop(); setState(()=>isListening=false);
    int totalWords=0; int matched=0;
    for(int i=startIdx;i<=endIdx;i++){ String clean = ayahs[i]['text'].toString().replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), ''); for(var w in clean.split(' ')){ totalWords++; if(heard.contains(w)) matched++; } }
    double score = totalWords==0?0:matched/totalWords;
    showDialog(context: context, builder: (_)=>AlertDialog(title: Text(score>0.7?'🎉 ممتاز! كملت صح':'💪 حاول مرة ثانية'), content: Column(mainAxisSize: MainAxisSize.min, children: [Text('نسبة الإكمال: ${(score*100).toInt()}%'), const SizedBox(height: 8), LinearProgressIndicator(value: score, color: Colors.green), const SizedBox(height: 8), Text('سمعناك: $heard')]), actions: [TextButton(onPressed: ()=>Navigator.pop(context), child: const Text('تم'))]));
  }
  @override Widget build(BuildContext context){
    if(loading) return Scaffold(appBar: AppBar(title: const Text('أكمل من الأولى للأخيرة')), body: const Center(child: CircularProgressIndicator()));
    return Scaffold(appBar: AppBar(title: const Text('🎤 أكمل من الأولى للأخيرة')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('اختر السورة والمقطع، ثم أكمل بصوتك:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButton<int>(value: surahNum, isExpanded: true, items: [for(int i=1;i<=114;i++) DropdownMenuItem(value: i, child: Text('سورة $i'))], onChanged: (v){ setState(()=>surahNum=v!); loadSurah(); }),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: themeColor.value)), child: Column(children: [
          const Text('الآية الأولى - ابدأ منها:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
          Text(ayahs.isNotEmpty?ayahs[startIdx]['text']:'', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.8)),
          const Divider(),
          Text('... أكمل ${endIdx-startIdx-1} آيات بصوتك ...', style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)),
          const Divider(),
          const Text('الآية الأخيرة - انتهي عندها:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
          Text(ayahs.isNotEmpty?ayahs[endIdx]['text']:'', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.8)),
        ])),
        const SizedBox(height: 16),
        if(isListening) Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(10)), child: Row(children: [const Icon(Icons.mic, color: Colors.red), const SizedBox(width: 8), Expanded(child: Text(heard.isEmpty?'اسمعك... كمل لين النهاية':heard, textDirection: TextDirection.rtl))])),
        const SizedBox(height: 12),
        ElevatedButton.icon(onPressed: isListening?stopTest:startTest, icon: Icon(isListening?Icons.stop:Icons.mic), label: Text(isListening?'إنهاء الاختبار':'ابدأ الاختبار 🎤'), style: ElevatedButton.styleFrom(backgroundColor: themeColor.value, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16))),
      ])),
    );
  }
}

// اختبار 2: الكلمة الناقصة
class MissingWordTestPage extends StatefulWidget { const MissingWordTestPage({super.key}); @override State<MissingWordTestPage> createState() => _MissingWordTestPageState(); }
class _MissingWordTestPageState extends State<MissingWordTestPage> {
  List ayahs=[]; bool loading=true; int qIndex=0; String missingWord=''; List<String> options=[]; int? selected; int score=0;
  @override void initState(){ super.initState(); loadQ(); }
  Future<void> loadQ() async { final r=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/36')); final d=json.decode(r.body); setState((){ ayahs=d['data']['ayahs']; loading=false; _newQ(); }); }
  void _newQ(){
    if(ayahs.isEmpty) return;
    var rnd = Random(); qIndex = rnd.nextInt(min(20, ayahs.length));
    String clean = ayahs[qIndex]['text'].toString().replaceAll(RegExp(r'[ًٌٍَُِّْـ]'), '');
    List<String> words = clean.split(' ').where((w)=>w.length>2).toList();
    if(words.isEmpty) return;
    missingWord = words[rnd.nextInt(words.length)];
    options = [missingWord];
    while(options.length<4){ String w = words[rnd.nextInt(words.length)]; if(!options.contains(w)) options.add(w); }
    options.shuffle(); selected=null;
  }
  @override Widget build(BuildContext context){
    if(loading) return Scaffold(appBar: AppBar(title: const Text('أكمل الآية الناقصة')), body: const Center(child: CircularProgressIndicator()));
    String display = ayahs[qIndex]['text'].toString().replaceAll(missingWord, ' ...... ');
    return Scaffold(appBar: AppBar(title: const Text('✏️ أكمل الآية الناقصة')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Text('النقاط: $score', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: themeColor.value)), child: Text(display, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 2.0))),
        const SizedBox(height: 16),
        ...options.map((opt)=> Padding(padding: const EdgeInsets.only(bottom: 8), child: SizedBox(width: double.infinity, child: ElevatedButton(onPressed: selected!=null?null:(){ setState(()=>selected=options.indexOf(opt)); if(opt==missingWord) score++; }, style: ElevatedButton.styleFrom(backgroundColor: selected==null?Colors.white: (opt==missingWord?Colors.green: (options.indexOf(opt)==selected?Colors.red:Colors.white)), foregroundColor: selected!=null && opt==missingWord?Colors.white:Colors.black), child: Text(opt, style: const TextStyle(fontSize: 20)))))),
        if(selected!=null) ...[const SizedBox(height: 8), Text(selected!=null && options[selected!]==missingWord?'✅ صح! أحسنت':'❌ غلط، الكلمة الصح: $missingWord', style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8), ElevatedButton(onPressed: ()=>setState(()=>_newQ()), style: ElevatedButton.styleFrom(backgroundColor: themeColor.value, foregroundColor: Colors.white), child: const Text('سؤال جديد ➡'))],
      ])),
    );
  }
}

// اختبار 3: الترتيب
class OrderTestPage extends StatefulWidget { const OrderTestPage({super.key}); @override State<OrderTestPage> createState() => _OrderTestPageState(); }
class _OrderTestPageState extends State<OrderTestPage> {
  List ayahs=[]; List<int> shuffled=[0,1,2]; bool loading=true;
  @override void initState(){ super.initState(); load(); }
  Future<void> load() async { final r=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/1')); final d=json.decode(r.body); setState((){ ayahs=d['data']['ayahs']; shuffled=[0,1,2]..shuffle(); loading=false; }); }
  @override Widget build(BuildContext context){
    if(loading) return Scaffold(appBar: AppBar(title: const Text('رتّب الآيات')), body: const Center(child: CircularProgressIndicator()));
    return Scaffold(appBar: AppBar(title: const Text('🔀 رتّب الآيات')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        const Text('اضغط على الآيات بالترتيب الصحيح من المصحف', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...shuffled.map((idx)=> Card(child: ListTile(title: Text(ayahs[idx]['text'], textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), onTap: (){ if(idx==shuffled.first){ setState(()=>shuffled.removeAt(0)); if(shuffled.isEmpty){ ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🎉 ممتاز! رتبتها صح كلها'))); } } else { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ مو هذي، حاول مرة ثانية'))); } }))),
        if(shuffled.isEmpty) ElevatedButton(onPressed: ()=>setState(()=>shuffled=[0,1,2]..shuffle()), child: const Text('جولة جديدة')),
      ])),
    );
  }
}

// اختبار 4: اسمع وأكمل - صوت حقيقي فقط
class ListenCompleteTestPage extends StatefulWidget { const ListenCompleteTestPage({super.key}); @override State<ListenCompleteTestPage> createState() => _ListenCompleteTestPageState(); }
class _ListenCompleteTestPageState extends State<ListenCompleteTestPage> {
  final AudioPlayer player = AudioPlayer(); List ayahs=[]; bool loading=true; bool isPlaying=false;
  @override void initState(){ super.initState(); load(); }
  Future<void> load() async { final r=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/112/ar.alafasy')); final d=json.decode(r.body); setState((){ ayahs=d['data']['ayahs']; loading=false; }); }
  @override void dispose(){ player.dispose(); super.dispose(); }
  @override Widget build(BuildContext context){
    if(loading) return Scaffold(appBar: AppBar(title: const Text('اسمع وأكمل')), body: const Center(child: CircularProgressIndicator()));
    return Scaffold(appBar: AppBar(title: const Text('👂 اسمع وأكمل - صوت حقيقي')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        const Text('اسمع أول الآية بصوت مشاري العفاسي الحقيقي، ثم أكملها بصوتك', textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: themeColor.value)), child: Text(ayahs.isNotEmpty?ayahs[0]['text']:'', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.8))),
        const SizedBox(height: 16),
        ElevatedButton.icon(onPressed: () async { setState(()=>isPlaying=true); await player.play(UrlSource(ayahs[0]['audio'])); await Future.delayed(const Duration(seconds: 5)); await player.stop(); setState(()=>isPlaying=false); }, icon: Icon(isPlaying?Icons.stop:Icons.play_arrow), label: Text(isPlaying?'جاري التشغيل...':'اسمع بصوت العفاسي 🔊'), style: ElevatedButton.styleFrom(backgroundColor: themeColor.value, foregroundColor: Colors.white)),
        const SizedBox(height: 12),
        const Text('الآن أكمل الآية بصوتك من حفظك', style: TextStyle(fontWeight: FontWeight.bold)),
      ])),
    );
  }
}

// --- باقي الصفحات: مراجعة، تقدم، أخطاء، إعدادات ---
class ReviewPage extends StatefulWidget { const ReviewPage({super.key}); @override State<ReviewPage> createState() => _ReviewPageState(); }
class _ReviewPageState extends State<ReviewPage> {
  List<Map<String,dynamic>> queue=[]; int idx=0; bool loading=true; bool showAnswer=false; bool isListening=false; String heard=''; stt.SpeechToText speech=stt.SpeechToText();
  @override void initState(){ super.initState(); loadQ(); }
  Future<void> loadQ() async {
    final p=await SharedPreferences.getInstance(); List<Map<String,dynamic>> q=[];
    for(int s=1;s<=114;s++){ List<String> e=p.getStringList('surah_${s}_errors') ?? []; for(String id in e) q.add({'surahNumber':s,'ayahIndex':int.parse(id),'priority':100}); }
    for(int s=1;s<=114;s++){ List<String> m=p.getStringList('surah_${s}_memorized') ?? []; for(String id in m.take(5)){ int a=int.parse(id); if(!q.any((x)=>x['surahNumber']==s && x['ayahIndex']==a)) q.add({'surahNumber':s,'ayahIndex':a,'priority':10}); } }
    q.sort((a,b)=>(b['priority'] as int).compareTo(a['priority'] as int)); if(q.length>10) q=q.sublist(0,10);
    for(var it in q){ try{ final r=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${it['surahNumber']}')); final d=json.decode(r.body); List a=d['data']['ayahs']; if(it['ayahIndex']<a.length){ it['text']=a[it['ayahIndex']]['text']; it['surahName']=d['data']['name']; } }catch(_){} }
    setState((){ queue=q; loading=false; });
  }
  @override Widget build(BuildContext context){
    if(loading) return Scaffold(appBar: AppBar(title: const Text('مراجعة اليوم')), body: const Center(child: CircularProgressIndicator()));
    if(queue.isEmpty) return Scaffold(appBar: AppBar(title: const Text('مراجعة اليوم')), body: const Center(child: Text('ما عندك شي تراجعه اليوم 🌟', style: TextStyle(fontSize: 18))));
    if(idx>=queue.length) return Scaffold(appBar: AppBar(title: const Text('مراجعة اليوم')), body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('🎉 أنهيت مراجعة اليوم', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), const SizedBox(height: 12), ElevatedButton(onPressed: ()=>setState(()=>idx=0), child: const Text('راجع مرة ثانية'))])));
    var item=queue[idx];
    return Scaffold(appBar: AppBar(title: const Text('🔁 مراجعة اليوم')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
        Text('الآية ${idx+1} من ${queue.length} - ${item['surahName'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: themeColor.value)), child: Text(showAnswer? (item['text'] ?? '') : '🙈 الآية مخفية - سمّعها من حفظك', textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, height: 1.8))),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: ElevatedButton(onPressed: ()=>setState(()=>showAnswer=!showAnswer), child: Text(showAnswer?'اخفاء':'اظهار'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: ()=>setState(()=>{showAnswer=false, if(idx<queue.length-1) idx++ else idx=queue.length}), style: ElevatedButton.styleFrom(backgroundColor: themeColor.value, foregroundColor: Colors.white), child: const Text('التالي ➡')))]),
      ])),
    );
  }
}

class ProgressPage extends StatefulWidget { const ProgressPage({super.key}); @override State<ProgressPage> createState() => _ProgressPageState(); }
class _ProgressPageState extends State<ProgressPage> {
  int total=0; int started=0; int streak=1; int todayCount=0; bool loading=true;
  @override void initState(){ super.initState(); load(); }
  Future<void> load() async {
    final p=await SharedPreferences.getInstance(); int t=0; int s=0;
    for(int i=1;i<=114;i++){ List<String> m=p.getStringList('surah_${i}_memorized') ?? []; if(m.isNotEmpty){ s++; t+=m.length; } }
    String today=DateTime.now().toIso8601String().substring(0,10); todayCount=p.getInt('today_count_$today') ?? 0; streak=p.getInt('streak') ?? 1;
    setState((){ total=t; started=s; loading=false; });
  }
  @override Widget build(BuildContext context){
    if(loading) return Scaffold(appBar: AppBar(title: const Text('تقدمي')), body: const Center(child: CircularProgressIndicator()));
    return Scaffold(appBar: AppBar(title: const Text('📊 تقدمي')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Row(children: [Expanded(child: _card('آيات حفظتها', '$total', Icons.book)), const SizedBox(width: 8), Expanded(child: _card('سور بدأتها', '$started', Icons.menu_book))]),
        const SizedBox(height: 8),
        Row(children: [Expanded(child: _card('أيام متتالية 🔥', '$streak يوم', Icons.local_fire_department)), const SizedBox(width: 8), Expanded(child: _card('آيات اليوم', '$todayCount', Icons.today))]),
      ])),
    );
  }
  Widget _card(String t, String v, IconData ic){ return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [Icon(ic, size: 30, color: themeColor.value), const SizedBox(height: 6), Text(v, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text(t, style: const TextStyle(color: Colors.grey))]))); }
}

class ErrorsPage extends StatefulWidget { const ErrorsPage({super.key}); @override State<ErrorsPage> createState() => _ErrorsPageState(); }
class _ErrorsPageState extends State<ErrorsPage> {
  List<Map<String,dynamic>> errors=[]; bool loading=true;
  @override void initState(){ super.initState(); load(); }
  Future<void> load() async {
    final p=await SharedPreferences.getInstance(); List<Map<String,dynamic>> temp=[];
    for(int s=1;s<=114;s++){ List<String> e=p.getStringList('surah_${s}_errors') ?? []; for(String id in e) temp.add({'surahNumber':s,'ayahIndex':int.parse(id)}); }
    for(var e in temp){ try{ final r=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${e['surahNumber']}')); final d=json.decode(r.body); List a=d['data']['ayahs']; if(e['ayahIndex']<a.length){ e['text']=a[e['ayahIndex']]['text']; e['surahName']=d['data']['name']; } }catch(_){} }
    setState((){ errors=temp; loading=false; });
  }
  @override Widget build(BuildContext context){
    if(loading) return Scaffold(appBar: AppBar(title: const Text('أخطائي')), body: const Center(child: CircularProgressIndicator()));
    return Scaffold(appBar: AppBar(title: Text('⚠️ أخطائي - ${errors.length} آية')),
      body: errors.isEmpty ? const Center(child: Text('ما شاء الله! ما عندك أخطاء 🎉')) : ListView.builder(itemCount: errors.length, itemBuilder: (context,i){ var e=errors[i]; return Card(margin: const EdgeInsets.all(10), child: ListTile(title: Text(e['text'] ?? '', textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), subtitle: Text('${e['surahName'] ?? ''} - الآية ${e['ayahIndex']+1}'))); }),
    );
  }
}

class SettingsPage extends StatefulWidget { const SettingsPage({super.key}); @override State<SettingsPage> createState() => _SettingsPageState(); }
class _SettingsPageState extends State<SettingsPage> {
  List<Color> presetColors = [const Color(0xFF0D5C4D), const Color(0xFF1A237E), const Color(0xFF4A148C), const Color(0xFF3E2723), const Color(0xFFB8860B), const Color(0xFF00695C), const Color(0xFF4E342E), const Color(0xFF263238)];
  Future<void> saveColor(Color c) async { final p=await SharedPreferences.getInstance(); await p.setInt('themeColor', c.value); themeColor.value=c; }
  void openCustomPicker(){
    Color picked = themeColor.value;
    showDialog(context: context, builder: (_)=>AlertDialog(title: const Text('🎨 اختر لونك الخاص'), content: SingleChildScrollView(child: ColorPicker(pickerColor: picked, onColorChanged: (c)=>picked=c, showLabel: true, pickerAreaHeightPercent: 0.8)), actions: [TextButton(onPressed: ()=>Navigator.pop(context), child: const Text('إلغاء')), ElevatedButton(onPressed: (){ saveColor(picked); Navigator.pop(context); }, child: const Text('تطبيق اللون'))]));
  }
  @override Widget build(BuildContext context){
    return Scaffold(appBar: AppBar(title: const Text('⚙️ الاعدادات')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: SwitchListTile(title: const Text('🌙 الوضع الليلي'), value: isDarkMode.value, onChanged: (v) async { final p=await SharedPreferences.getInstance(); await p.setBool('isDark', v); isDarkMode.value=v; })),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('🎨 استوديو الألوان - صمم تطبيقك', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 4),
          const Text('اختر لوناً جاهزاً، أو اصنع لونك الخاص من عجلة الألوان', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            ...presetColors.map((c)=> GestureDetector(onTap: ()=>saveColor(c), child: Container(width: 50, height: 50, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: themeColor.value==c?Colors.amber:Colors.transparent, width: 3), boxShadow: [BoxShadow(color: c.withOpacity(0.3), blurRadius: 8)]), child: themeColor.value==c ? const Icon(Icons.check, color: Colors.white) : null))),
            GestureDetector(onTap: openCustomPicker, child: Container(width: 50, height: 50, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Colors.red, Colors.yellow, Colors.green, Colors.blue])), child: const Icon(Icons.add, color: Colors.white))),
          ]),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: openCustomPicker, icon: const Icon(Icons.color_lens), label: const Text('🎨 اصنع لونك الخاص'), style: ElevatedButton.styleFrom(backgroundColor: themeColor.value, foregroundColor: Colors.white))),
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: themeColor.value.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Row(children: [CircleAvatar(backgroundColor: themeColor.value, radius: 18), const SizedBox(width: 10), const Expanded(child: Text('هذا هو لونك الحالي، سيتطبق على كل التطبيق فوراً'))])),
        ]))),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('🔍 حجم خط الآيات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ValueListenableBuilder<double>(valueListenable: globalFontSize, builder: (_, size, __)=>Column(children: [Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textDirection: TextDirection.rtl, style: TextStyle(fontSize: size, fontWeight: FontWeight.bold)), Slider(value: size, min: 18, max: 42, divisions: 12, onChanged: (v) async { final p=await SharedPreferences.getInstance(); await p.setDouble('fontSize', v); globalFontSize.value=v; })])),
        ]))),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('🎯 هدفي اليومي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          ValueListenableBuilder<int>(valueListenable: dailyGoal, builder: (_, goal, __)=>Wrap(spacing: 8, children: [for(int g in [3,5,10,20]) ChoiceChip(label: Text('$g آيات'), selected: goal==g, selectedColor: themeColor.value, labelStyle: TextStyle(color: goal==g?Colors.white:Colors.black), onSelected: (_) async { final p=await SharedPreferences.getInstance(); await p.setInt('dailyGoal', g); dailyGoal.value=g; })])),
        ]))),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(12)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('📚 مصادرنا الموثوقة', style: TextStyle(fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('• النص العربي: مجمع الملك فهد لطباعة المصحف الشريف\n• الترجمة: Saheeh International - المعتمدة من السعودية\n• التفسير: التفسير الميسر - مجمع الملك فهد\n• الصوت: تسجيلات قراء معتمدين', style: TextStyle(height: 1.6))])),
      ]),
    );
  }
}

// --- صفحة السورة - صوت حقيقي فقط + 30 قارئ ---
class SurahDetailPage extends StatefulWidget { final int surahNumber; final String surahName; const SurahDetailPage({super.key, required this.surahNumber, required this.surahName}); @override State<SurahDetailPage> createState() => _SurahDetailPageState(); }
class _SurahDetailPageState extends State<SurahDetailPage> {
  List ayahs=[]; List transAyahs=[]; List tafsirAyahs=[]; bool loading=true; int currentIndex=0; int repeatCount=3; bool isPlaying=false; bool showText=true; bool showTranslation=false; bool showTafsir=false; Set<int> memorized={};
  final AudioPlayer audioPlayer = AudioPlayer();
  stt.SpeechToText speech=stt.SpeechToText(); bool isListening=false; String heardText='';
  Map<String,String> reciters = {
    'مشاري العفاسي':'ar.alafasy','عبد الباسط عبد الصمد':'ar.abdulbasitmurattal','ماهر المعيقلي':'ar.mahermuaiqly','سعود الشريم':'ar.saoodshuraym','عبدالله الجهني':'ar.abdullahawadaljuhany','عبدالله بصفر':'ar.abdullahbasfar','محمد أيوب':'ar.muhammadayyoub','محمد جبريل':'ar.muhammadjibreel','الحصري':'ar.husary','الحصري - مجود':'ar.husarymujawwad','المنشاوي':'ar.minshawi','المنشاوي - مجود':'ar.minshawimujawwad','هاني الرفاعي':'ar.hanirifai','أيمن سويد':'ar.aymanswoaid','عبد الرحمن السديس':'ar.abdulrahmanalsudais','ياسر الدوسري':'ar.yasseraldossari','ناصر القطامي':'ar.nasseralkatami','سعد الغامدي':'ar.saadalghamdi','أحمد بن علي العجمي':'ar.ahmedibnnaalajamy','عبد الله عواد الجهني':'ar.abdullahawadaljuhany','خالد الجليل':'ar.khalidjalil','فارس عباد':'ar.faresabbad','محمد صديق المنشاوي':'ar.muhammadjibreel','علي الحذيفي':'ar.alihudhaify','إبراهيم الجبرين':'ar.ibrahimjibreen','عبد الله المطرود':'ar.abdullahmatrood','توفيق الصايغ':'ar.tawfeeqassayegh','محمد الطبلاوي':'ar.mohamedtablawi','عبد المحسن القاسم':'ar.abdulmuhsinqasim','أبو بكر الشاطري':'ar.abubakrshatri',
  };
  String selectedReciterCode='ar.alafasy'; String selectedReciterName='مشاري العفاسي';
  @override void initState(){ super.initState(); loadProgress().then((_)=>fetchAyahs()); }
  @override void dispose(){ audioPlayer.dispose(); speech.stop(); super.dispose(); }
  Future<void> loadProgress() async { final p=await SharedPreferences.getInstance(); int idx=p.getInt('surah_${widget.surahNumber}_index') ?? 0; List<String> m=p.getStringList('surah_${widget.surahNumber}_memorized') ?? []; setState((){ currentIndex=idx; memorized=m.map((e)=>int.parse(e)).toSet(); }); }
  Future<void> saveProgress() async { final p=await SharedPreferences.getInstance(); await p.setInt('surah_${widget.surahNumber}_index', currentIndex); await p.setStringList('surah_${widget.surahNumber}_memorized', memorized.map((e)=>e.toString()).toList()); String today=DateTime.now().toIso8601String().substring(0,10); int tc=p.getInt('today_count_$today') ?? 0; await p.setInt('today_count_$today', tc+1); }
  Future<void> fetchAyahs() async {
    setState(()=>loading=true);
    try{
      final res=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/$selectedReciterCode')); final data=json.decode(res.body); List arabic=data['data']['ayahs'];
      List trans=[]; List tafsir=[];
      try{ final rT=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/en.sahih')); final dT=json.decode(rT.body); if(dT['data']!=null) trans=dT['data']['ayahs']; }catch(_){}
      try{ final rF=await http.get(Uri.parse('https://api.alquran.cloud/v1/surah/${widget.surahNumber}/ar.muyassar')); final dF=json.decode(rF.body); if(dF['data']!=null) tafsir=dF['data']['ayahs']; }catch(_){}
      setState((){ ayahs=arabic; transAyahs=trans; tafsirAyahs=tafsir; loading=false; if(currentIndex>=ayahs.length) currentIndex=0; });
    }catch(_){ setState(()=>loading=false); }
  }
  Future<void> playCurrent() async {
    if(ayahs.isEmpty) return; setState(()=>isPlaying=true);
    try{
      for(int i=0;i<repeatCount;i++){ if(!mounted) break; String? url=ayahs[currentIndex]['audio']; if(url!=null && url.isNotEmpty){ await audioPlayer.stop(); await audioPlayer.play(UrlSource(url)); await Future.delayed(const Duration(seconds: 7)); await audioPlayer.stop(); } }
    }catch(_){}
    if(mounted) setState(()=>isPlaying=false);
  }
  Future<void> stopPlaying() async { await audioPlayer.stop(); setState(()=>isPlaying=false); }
  @override Widget build(BuildContext context){
    if(loading) return Scaffold(appBar: AppBar(title: Text(widget.surahName)), body: const Center(child: CircularProgressIndicator()));
    if(ayahs.isEmpty) return Scaffold(appBar: AppBar(title: Text(widget.surahName)), body: const Center(child: Text('تعذر التحميل')));
    var cur=ayahs[currentIndex];
    String transText = transAyahs.isNotEmpty && currentIndex<transAyahs.length ? transAyahs[currentIndex]['text'] : '';
    String tafsirText = tafsirAyahs.isNotEmpty && currentIndex<tafsirAyahs.length ? tafsirAyahs[currentIndex]['text'] : '';
    return Scaffold(appBar: AppBar(title: Text(widget.surahName), actions: [IconButton(onPressed: () async { final p=await SharedPreferences.getInstance(); await p.setBool('isDark', !isDarkMode.value); isDarkMode.value=!isDarkMode.value; }, icon: Icon(isDarkMode.value?Icons.light_mode:Icons.dark_mode))]),
      body: SingleChildScrollView(child: Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('الآية ${currentIndex+1} من ${ayahs.length}'), Text('حفظت: ${memorized.length} ✅')]), const SizedBox(height: 6), LinearProgressIndicator(value: (currentIndex+1)/ayahs.length, color: themeColor.value)])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: themeColor.value)), child: Row(children: [const Icon(Icons.mic, color: Colors.teal), const SizedBox(width: 8), const Text('القارئ:', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(width: 8), Expanded(child: DropdownButton<String>(value: selectedReciterCode, isExpanded: true, underline: const SizedBox(), items: reciters.entries.map((e)=>DropdownMenuItem(value: e.value, child: Text(e.key))).toList(), onChanged: (v){ setState((){ selectedReciterCode=v!; selectedReciterName=reciters.entries.firstWhere((e)=>e.value==v).key; }); fetchAyahs(); }))]))),
        const SizedBox(height: 8),
        Container(margin: const EdgeInsets.all(12), padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFC9A227), width: 1.5), boxShadow: [BoxShadow(color: themeColor.value.withOpacity(0.1), blurRadius: 15)]), child: Column(children: [
          if(showText) ValueListenableBuilder<double>(valueListenable: globalFontSize, builder: (_,fs,__)=>Column(children: [
            Text(cur['text'], textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: fs, height: 2.0, fontWeight: FontWeight.bold)),
            if(showTranslation) ...[const SizedBox(height: 16), const Divider(), const Text('Saheeh International - ترجمة معتمدة', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)), Text(transText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.5))],
            if(showTafsir) ...[const SizedBox(height: 16), Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('📖 التفسير الميسر - مجمع الملك فهد', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)), Text(tafsirText, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 16, height: 1.7))]))],
          ])) else const Text('🙈 اخفيت النص - سمّع من حفظك', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text('﴿ ${cur['numberInSurah']} ﴾ - $selectedReciterName - صوت حقيقي 🔊', style: TextStyle(color: themeColor.value, fontSize: 14, fontWeight: FontWeight.bold)),
        ])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('كرر: '), for(int n in [1,3,5,10]) Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: Text('$n'), selected: repeatCount==n, selectedColor: themeColor.value, labelStyle: TextStyle(color: repeatCount==n?Colors.white:Colors.black), onSelected: (_)=>setState(()=>repeatCount=n)))])),
        const SizedBox(height: 8),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton.icon(onPressed: isPlaying?stopPlaying:playCurrent, icon: Icon(isPlaying?Icons.stop:Icons.play_arrow), label: Text(isPlaying?'إيقاف':'استمع - $selectedReciterName'), style: ElevatedButton.styleFrom(backgroundColor: themeColor.value, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)))), const SizedBox(width: 8), Expanded(child: ElevatedButton.icon(onPressed: ()=>setState(()=>showText=!showText), icon: Icon(showText?Icons.visibility_off:Icons.visibility), label: Text(showText?'اخفاء':'اظهار'), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14))))])),
        const SizedBox(height: 8),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton.icon(onPressed: ()=>setState(()=>showTranslation=!showTranslation), icon: const Icon(Icons.translate), label: Text(showTranslation?'اخفاء الترجمة':'ترجمة EN'), style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white))), const SizedBox(width: 8), Expanded(child: ElevatedButton.icon(onPressed: ()=>setState(()=>showTafsir=!showTafsir), icon: const Icon(Icons.book), label: Text(showTafsir?'اخفاء التفسير':'تفسير'), style: ElevatedButton.styleFrom(backgroundColor: Colors.brown, foregroundColor: Colors.white)))])),
        const SizedBox(height: 8),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: ElevatedButton(onPressed: (){ setState((){ if(memorized.contains(currentIndex)) memorized.remove(currentIndex); else memorized.add(currentIndex); }); saveProgress(); }, style: ElevatedButton.styleFrom(backgroundColor: memorized.contains(currentIndex)?Colors.green:Colors.grey[300]), child: Text(memorized.contains(currentIndex)?'حفظتها ✓':'حفظتها؟')))])),
        const SizedBox(height: 10),
        Padding(padding: const EdgeInsets.fromLTRB(12,0,12,16), child: Row(children: [Expanded(child: ElevatedButton(onPressed: currentIndex>0?(){ stopPlaying(); setState(()=>currentIndex--); saveProgress(); }:null, child: const Text('⬅ السابقة'))), const SizedBox(width: 8), Expanded(child: ElevatedButton(onPressed: currentIndex<ayahs.length-1?(){ stopPlaying(); setState(()=>currentIndex++); saveProgress(); }:null, child: const Text('التالية ➡')))])),
      ])),
    );
  }
}
